--[[--
Lista os 100 maiores arquivos do aparelho (no Kindle, tudo em /mnt/us).
Tocar em um arquivo abre as ações: abrir, mostrar na pasta, copiar, mover, renomear e apagar.

@module koplugin.MaioresArquivos
--]]--

local ButtonDialog = require("ui/widget/buttondialog")
local DataStorage = require("datastorage")
local Device = require("device")
local DocumentRegistry = require("document/documentregistry")
local InfoMessage = require("ui/widget/infomessage")
local Menu = require("ui/widget/menu")
local PathChooser = require("ui/widget/pathchooser")
local Trapper = require("ui/trapper")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local ffiUtil = require("ffi/util")
local filemanagerutil = require("apps/filemanager/filemanagerutil")
local lfs = require("libs/libkoreader-lfs")
local util = require("util")

local QUANTIDADE = 100

local MaioresArquivos = WidgetContainer:extend{
    name = "maioresarquivos",
    is_doc_only = false,
}

function MaioresArquivos:init()
    self.ui.menu:registerToMainMenu(self)
end

function MaioresArquivos:addToMainMenu(menu_items)
    menu_items.maiores_arquivos = {
        text = "Maiores arquivos",
        sorting_hint = "tools",
        callback = function()
            Trapper:wrap(function() self:mostrar() end)
        end,
    }
end

local function primeiros(arquivos, quantidade)
    table.sort(arquivos, function(a, b)
        if a.tamanho ~= b.tamanho then return a.tamanho > b.tamanho end
        return a.caminho < b.caminho
    end)
    local maiores = {}
    for i = 1, math.min(quantidade, #arquivos) do
        maiores[i] = arquivos[i]
    end
    return maiores
end

--- Os maiores arquivos dentro de raiz, em ordem decrescente de tamanho.
function MaioresArquivos.buscar(raiz, quantidade)
    local arquivos = {}
    util.findFiles(raiz, function(caminho, nome, attr)
        table.insert(arquivos, { caminho = caminho, nome = nome, tamanho = attr.size or 0 })
    end)
    return primeiros(arquivos, quantidade)
end

--- Relê os arquivos da lista (mais o caminho novo, se houver), sem varrer tudo de novo.
function MaioresArquivos.reler(maiores, novo, quantidade)
    local arquivos, vistos = {}, {}
    local function incluir(caminho)
        local attr = lfs.attributes(caminho)
        if vistos[caminho] or not attr or attr.mode ~= "file" then return end
        vistos[caminho] = true
        table.insert(arquivos, { caminho = caminho, nome = ffiUtil.basename(caminho), tamanho = attr.size })
    end
    for _, arquivo in ipairs(maiores) do incluir(arquivo.caminho) end
    if novo then incluir(novo) end
    return primeiros(arquivos, quantidade)
end

local function dentroDe(caminho, pasta)
    return pasta ~= nil and (caminho .. "/"):sub(1, #pasta + 1) == pasta .. "/"
end

local function avisar(texto)
    UIManager:show(InfoMessage:new{ text = texto, icon = "notice-warning" })
end

function MaioresArquivos:mostrar()
    self.raiz = ffiUtil.realpath(Device.home_dir or G_reader_settings:readSetting("home_dir") or ".")
    local aviso = InfoMessage:new{ text = "Procurando os maiores arquivos…\n\nToque para cancelar." }
    UIManager:show(aviso)
    UIManager:forceRePaint()
    -- Em subprocesso, para a tela não travar enquanto varre o armazenamento
    local terminou, maiores = Trapper:dismissableRunInSubprocess(function()
        return MaioresArquivos.buscar(self.raiz, QUANTIDADE)
    end, aviso)
    UIManager:close(aviso)
    if not terminou then return end
    if not maiores or #maiores == 0 then
        UIManager:show(InfoMessage:new{ text = "Nenhum arquivo encontrado em " .. self.raiz })
        return
    end

    self.maiores = maiores
    local titulo, itens = self:montarLista()
    self.lista = Menu:new{
        title = titulo,
        item_table = itens,
        covers_fullscreen = true,
        is_borderless = true,
        is_popout = false,
    }
    UIManager:show(self.lista)
end

function MaioresArquivos:montarLista()
    local itens, total = {}, 0
    for i, arquivo in ipairs(self.maiores) do
        total = total + arquivo.tamanho
        itens[i] = {
            text = i .. ". " .. arquivo.nome,
            mandatory = util.getFriendlySize(arquivo.tamanho),
            callback = function() self:mostrarAcoes(arquivo) end,
        }
    end
    return string.format("%d maiores arquivos (%s)", #itens, util.getFriendlySize(total)), itens
end

function MaioresArquivos:atualizarLista(novo)
    self.maiores = MaioresArquivos.reler(self.maiores, novo, QUANTIDADE)
    local titulo, itens = self:montarLista()
    self.lista:switchItemTable(titulo, itens, math.min(self.lista.page * self.lista.perpage, #itens))
end

--- FileManager com os ganchos deste plugin: as operações (confirmação, .sdr, histórico e
-- coleções) são as do próprio KOReader, que no leitor não tem uma instância aberta.
function MaioresArquivos:gerenciador(campos)
    local FileManager = require("apps/filemanager/filemanager")
    local destino
    local function executar(metodo, mensagem)
        return function(fm, de, para)
            local aviso = InfoMessage:new{ text = mensagem }
            UIManager:show(aviso)
            UIManager:forceRePaint()
            local ok = FileManager[metodo](fm, de, para)
            UIManager:close(aviso)
            destino = lfs.attributes(para, "mode") == "directory"
                and ffiUtil.joinPath(para, ffiUtil.basename(de)) or para
            return ok
        end
    end
    campos = campos or {}
    campos.moveFile = executar("moveFile", "Movendo…")
    campos.copyRecursive = executar("copyRecursive", "Copiando…")
    campos.onRefresh = function()
        if FileManager.instance then FileManager.instance:onRefresh() end
        self:atualizarLista(destino)
    end
    return setmetatable(campos, { __index = FileManager })
end

function MaioresArquivos:escolherPasta(arquivo, mover)
    UIManager:show(PathChooser:new{
        title = mover and "Mover: segure a pasta de destino" or "Copiar: segure a pasta de destino",
        path = ffiUtil.dirname(arquivo.caminho),
        select_file = false,
        show_files = false,
        onConfirm = function(pasta)
            -- depois que o seletor de pasta fechar
            UIManager:nextTick(function() self:colar(arquivo, pasta, mover) end)
        end,
    })
end

function MaioresArquivos:colar(arquivo, pasta, mover)
    if not dentroDe(pasta, self.raiz) then
        avisar("Escolha uma pasta dentro de " .. self.raiz)
        return
    end
    if pasta == ffiUtil.dirname(arquivo.caminho) then
        avisar("O arquivo já está nessa pasta.")
        return
    end
    if not mover then
        -- o cp deixaria um arquivo incompleto se o espaço acabasse no meio
        local livre = util.diskUsage(pasta).available
        if livre and livre < arquivo.tamanho then
            avisar("Espaço insuficiente para copiar.\n\nArquivo: " .. util.getFriendlySize(arquivo.tamanho)
                .. "\nLivre: " .. util.getFriendlySize(livre))
            return
        end
    end
    self:gerenciador{ clipboard = arquivo.caminho, cutfile = mover }:pasteFileFromClipboard(pasta)
end

function MaioresArquivos:mostrarAcoes(arquivo)
    local caminho = arquivo.caminho
    if lfs.attributes(caminho, "mode") ~= "file" then
        avisar("O arquivo não existe mais:\n" .. caminho)
        self:atualizarLista()
        return
    end
    local aberto = self.ui.document ~= nil and ffiUtil.realpath(self.ui.document.file) == caminho
    local titulo = caminho .. "\n\n" .. util.getFriendlySize(arquivo.tamanho)
    if aberto then
        titulo = titulo .. "\n\nEste livro está aberto: feche-o para mover, renomear ou apagar."
    elseif dentroDe(caminho, ffiUtil.realpath(DataStorage:getDataDir()))
            or dentroDe(caminho, self.raiz .. "/system")
            or caminho:sub(#self.raiz + 1, #self.raiz + 2) == "/." then
        titulo = titulo .. "\n\n⚠ Arquivo do KOReader ou do sistema: mover, renomear ou apagar pode causar problemas."
    end

    local dialogo
    local function botao(texto, habilitado, acao)
        return {
            text = texto,
            enabled = habilitado,
            callback = function()
                UIManager:close(dialogo)
                acao()
            end,
        }
    end
    local function fecharLista() UIManager:close(self.lista) end
    dialogo = ButtonDialog:new{
        title = titulo,
        buttons = {
            {
                botao("Abrir", not aberto and DocumentRegistry:hasProvider(caminho) and true or false, function()
                    filemanagerutil.openFile(self.ui, caminho, fecharLista)
                end),
                filemanagerutil.genShowFolderButton(caminho, function()
                    UIManager:close(dialogo)
                    fecharLista()
                end),
            },
            {
                botao("Copiar para…", true, function() self:escolherPasta(arquivo, false) end),
                botao("Mover para…", not aberto, function() self:escolherPasta(arquivo, true) end),
            },
            {
                botao("Renomear", not aberto, function()
                    self:gerenciador():showRenameFileDialog(caminho, true)
                end),
                botao("Apagar", not aberto, function()
                    local fm = self:gerenciador()
                    fm:showDeleteFileDialog(caminho, fm.onRefresh)
                end),
            },
        },
    }
    UIManager:show(dialogo)
end

return MaioresArquivos

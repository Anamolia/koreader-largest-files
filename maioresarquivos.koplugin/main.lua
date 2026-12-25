--[[--
Lista os 100 maiores arquivos do aparelho (no Kindle, tudo em /mnt/us).
Só mostra: não apaga nem altera nada.

@module koplugin.MaioresArquivos
--]]--

local Device = require("device")
local InfoMessage = require("ui/widget/infomessage")
local Menu = require("ui/widget/menu")
local Trapper = require("ui/trapper")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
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

--- Os maiores arquivos dentro de raiz, em ordem decrescente de tamanho.
function MaioresArquivos.buscar(raiz, quantidade)
    local arquivos = {}
    util.findFiles(raiz, function(caminho, nome, attr)
        table.insert(arquivos, { caminho = caminho, nome = nome, tamanho = attr.size or 0 })
    end)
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

function MaioresArquivos:mostrar()
    local raiz = Device.home_dir or G_reader_settings:readSetting("home_dir") or "."
    local aviso = InfoMessage:new{ text = "Procurando os maiores arquivos…\n\nToque para cancelar." }
    UIManager:show(aviso)
    UIManager:forceRePaint()
    -- Em subprocesso, para a tela não travar enquanto varre o armazenamento
    local terminou, maiores = Trapper:dismissableRunInSubprocess(function()
        return MaioresArquivos.buscar(raiz, QUANTIDADE)
    end, aviso)
    UIManager:close(aviso)
    if not terminou then return end
    if not maiores or #maiores == 0 then
        UIManager:show(InfoMessage:new{ text = "Nenhum arquivo encontrado em " .. raiz })
        return
    end

    local itens, total = {}, 0
    for i, arquivo in ipairs(maiores) do
        local tamanho = util.getFriendlySize(arquivo.tamanho)
        total = total + arquivo.tamanho
        itens[i] = {
            text = i .. ". " .. arquivo.nome,
            mandatory = tamanho,
            callback = function()
                UIManager:show(InfoMessage:new{ text = arquivo.caminho .. "\n\n" .. tamanho })
            end,
        }
    end
    UIManager:show(Menu:new{
        title = string.format("%d maiores arquivos (%s)", #itens, util.getFriendlySize(total)),
        item_table = itens,
        covers_fullscreen = true,
        is_borderless = true,
        is_popout = false,
    })
end

return MaioresArquivos

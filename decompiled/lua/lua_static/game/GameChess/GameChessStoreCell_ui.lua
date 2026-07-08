----------------------------
-- Author: Elex
-- Date: 2021-06-18 Friday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local GameChessStoreCell_ui = class("GameChessStoreCell_ui")

--#ui propertys


--#function
function GameChessStoreCell_ui:create(owner, viewType, paramTable)
	local ret = GameChessStoreCell_ui.new()
	CustomUtility:LoadUi("GameChessStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessStoreCell_ui:initLang()
end

function GameChessStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessStoreCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function GameChessStoreCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

return GameChessStoreCell_ui


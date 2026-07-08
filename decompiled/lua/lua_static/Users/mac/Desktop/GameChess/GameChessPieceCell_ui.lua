----------------------------
-- Author: Elex
-- Date: 2021-06-02 Wednesday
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
local GameChessPieceCell_ui = class("GameChessPieceCell_ui")

--#ui propertys


--#function
function GameChessPieceCell_ui:create(owner, viewType, paramTable)
	local ret = GameChessPieceCell_ui.new()
	CustomUtility:LoadUi("GameChessPieceCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessPieceCell_ui:initLang()
end

function GameChessPieceCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessPieceCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessPieceCell_ui:onClickButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickButton", pSender, event)
end

return GameChessPieceCell_ui


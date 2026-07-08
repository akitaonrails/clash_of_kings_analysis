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
local GameChessPlayerInfoView_ui = class("GameChessPlayerInfoView_ui")

--#ui propertys


--#function
function GameChessPlayerInfoView_ui:create(owner, viewType, paramTable)
	local ret = GameChessPlayerInfoView_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("GameChessPlayerInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessPlayerInfoView_ui:initLang()
end

function GameChessPlayerInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessPlayerInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessPlayerInfoView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return GameChessPlayerInfoView_ui


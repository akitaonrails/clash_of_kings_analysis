----------------------------
-- Author: Elex
-- Date: 2020-07-20 Monday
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
local FestivalActJoyForCompeteNode_ui = class("FestivalActJoyForCompeteNode_ui")

--#ui propertys


--#function
function FestivalActJoyForCompeteNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActJoyForCompeteNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActJoyForCompeteNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActJoyForCompeteNode_ui:initLang()
end

function FestivalActJoyForCompeteNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActJoyForCompeteNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActJoyForCompeteNode_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function FestivalActJoyForCompeteNode_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function FestivalActJoyForCompeteNode_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function FestivalActJoyForCompeteNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActJoyForCompeteNode_ui


----------------------------
-- Author: Elex
-- Date: 2024-12-03 Tuesday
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
local ChristmasSockView_ui = class("ChristmasSockView_ui")

--#ui propertys


--#function
function ChristmasSockView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ChristmasSockView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockView_ui:initLang()
end

function ChristmasSockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function ChristmasSockView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function ChristmasSockView_ui:onHangSockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHangSockClick", pSender, event)
end

function ChristmasSockView_ui:onRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordClick", pSender, event)
end

function ChristmasSockView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function ChristmasSockView_ui:onGetReward1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward1", pSender, event)
end

function ChristmasSockView_ui:onGetReward2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward2", pSender, event)
end

function ChristmasSockView_ui:onGetReward3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward3", pSender, event)
end

function ChristmasSockView_ui:onGetReward4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward4", pSender, event)
end

return ChristmasSockView_ui


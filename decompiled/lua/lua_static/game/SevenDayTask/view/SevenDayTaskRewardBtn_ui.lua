----------------------------
-- Author: Elex
-- Date: 2022-08-03 Wednesday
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
local SevenDayTaskRewardBtn_ui = class("SevenDayTaskRewardBtn_ui")

--#ui propertys


--#function
function SevenDayTaskRewardBtn_ui:create(owner, viewType, paramTable)
	local ret = SevenDayTaskRewardBtn_ui.new()
	CustomUtility:LoadUi("SevenDayTaskRewardBtn.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDayTaskRewardBtn_ui:initLang()
end

function SevenDayTaskRewardBtn_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayTaskRewardBtn_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDayTaskRewardBtn_ui:onGetTouch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTouch", pSender, event)
end

return SevenDayTaskRewardBtn_ui


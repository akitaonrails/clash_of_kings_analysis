----------------------------
-- Author: Elex
-- Date: 2021-09-27 Monday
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
local KingRoadView_v2021_ui = class("KingRoadView_v2021_ui")

--#ui propertys


--#function
function KingRoadView_v2021_ui:create(owner, viewType, paramTable)
	local ret = KingRoadView_v2021_ui.new()
	CustomUtility:LoadUi("KingRoadView_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRoadView_v2021_ui:initLang()
	LabelSmoker:setText(self.m_title, "9700366")
end

function KingRoadView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRoadView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRoadView_v2021_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone1", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone2", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone3", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone4", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone5", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone6", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone7(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone7", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone8", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone9(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone9", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone10", pSender, event)
end

function KingRoadView_v2021_ui:onClickMilestone11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMilestone11", pSender, event)
end

return KingRoadView_v2021_ui


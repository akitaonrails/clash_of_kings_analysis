----------------------------
-- Author: Elex
-- Date: 2020-09-10 Thursday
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
local FestivalActivitiesAllyGiftCell_v2_ui = class("FestivalActivitiesAllyGiftCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesAllyGiftCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAllyGiftCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAllyGiftCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAllyGiftCell_v2_ui:initLang()
	ButtonSmoker:setText(self.m_btnSend, "52034163")
end

function FestivalActivitiesAllyGiftCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAllyGiftCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAllyGiftCell_v2_ui:onClickBtnSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSend", pSender, event)
end

return FestivalActivitiesAllyGiftCell_v2_ui


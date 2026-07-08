----------------------------
-- Author: Elex
-- Date: 2019-07-12 Friday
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
local FestivalActCakeWarGetCakeTip_ui = class("FestivalActCakeWarGetCakeTip_ui")

--#ui propertys


--#function
function FestivalActCakeWarGetCakeTip_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCakeWarGetCakeTip_ui.new()
	CustomUtility:LoadUi("FestivalActCakeWarGetCakeTip.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCakeWarGetCakeTip_ui:initLang()
	LabelSmoker:setText(self.m_tips, "650286")
	LabelSmoker:setText(self.m_lb1, "101303")
end

function FestivalActCakeWarGetCakeTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCakeWarGetCakeTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCakeWarGetCakeTip_ui:onClickOKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOKBtn", pSender, event)
end

return FestivalActCakeWarGetCakeTip_ui


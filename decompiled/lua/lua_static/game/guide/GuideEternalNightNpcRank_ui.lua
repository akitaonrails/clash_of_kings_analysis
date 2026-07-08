----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local GuideEternalNightNpcRank_ui = class("GuideEternalNightNpcRank_ui")

--#ui propertys


--#function
function GuideEternalNightNpcRank_ui:create(owner, viewType, paramTable)
	local ret = GuideEternalNightNpcRank_ui.new()
	CustomUtility:LoadUi("GuideEternalNightNpcRank.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GuideEternalNightNpcRank_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "108100")
end

function GuideEternalNightNpcRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GuideEternalNightNpcRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GuideEternalNightNpcRank_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return GuideEternalNightNpcRank_ui


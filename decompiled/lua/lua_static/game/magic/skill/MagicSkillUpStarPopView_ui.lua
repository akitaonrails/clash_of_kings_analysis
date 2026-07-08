----------------------------
-- Author: Elex
-- Date: 2021-03-01 Monday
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
local MagicSkillUpStarPopView_ui = class("MagicSkillUpStarPopView_ui")

--#ui propertys


--#function
function MagicSkillUpStarPopView_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillUpStarPopView_ui.new()
	CustomUtility:LoadUi("MagicSkillUpStarPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicSkillUpStarPopView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
end

function MagicSkillUpStarPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillUpStarPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicSkillUpStarPopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MagicSkillUpStarPopView_ui:onStarUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStarUpClick", pSender, event)
end

function MagicSkillUpStarPopView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

return MagicSkillUpStarPopView_ui


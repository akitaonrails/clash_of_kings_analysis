----------------------------
-- Author: Elex
-- Date: 2021-03-29 Monday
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
local MagicSkillUpAwakenPopView_ui = class("MagicSkillUpAwakenPopView_ui")

--#ui propertys


--#function
function MagicSkillUpAwakenPopView_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillUpAwakenPopView_ui.new()
	CustomUtility:LoadUi("MagicSkillUpAwakenPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicSkillUpAwakenPopView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
	LabelSmoker:setText(self.txt_contentTitle2, "683177")
	ButtonSmoker:setText(self.m_btnHasAwaken, "175204")
end

function MagicSkillUpAwakenPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillUpAwakenPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicSkillUpAwakenPopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MagicSkillUpAwakenPopView_ui:onAwakenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwakenClick", pSender, event)
end

function MagicSkillUpAwakenPopView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function MagicSkillUpAwakenPopView_ui:onHasAwakenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHasAwakenClick", pSender, event)
end

return MagicSkillUpAwakenPopView_ui


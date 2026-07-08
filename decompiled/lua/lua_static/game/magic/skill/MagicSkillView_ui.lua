----------------------------
-- Author: Elex
-- Date: 2021-03-05 Friday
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
local MagicSkillView_ui = class("MagicSkillView_ui")

--#ui propertys


--#function
function MagicSkillView_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillView_ui.new()
	CustomUtility:LoadUi("MagicSkillView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicSkillView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
	LabelSmoker:setText(self.m_informationTxt, "102104")
	LabelSmoker:setText(self.m_informationAwakenTxt, "102104")
	MarqueeSmoker:setText(self.m_lbUPDesc, "176469")
	MarqueeSmoker:setText(self.m_lbAwakenDesc, "683162")
end

function MagicSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicSkillView_ui:onActiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveClick", pSender, event)
end

function MagicSkillView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function MagicSkillView_ui:onLevelUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLevelUpClick", pSender, event)
end

function MagicSkillView_ui:onStarUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStarUpClick", pSender, event)
end

function MagicSkillView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function MagicSkillView_ui:onAwakenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwakenClick", pSender, event)
end

function MagicSkillView_ui:onClickAwakenInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAwakenInformation", pSender, event)
end

function MagicSkillView_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_skill", "game.magic.skill.MagicSkillContentCell", 1, 5, "MagicSkillContentCell")
end

function MagicSkillView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicSkillView_ui


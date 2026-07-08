----------------------------
-- Author: Elex
-- Date: 2018-08-21 Tuesday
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
local MagicSkillActivePopView_ui = class("MagicSkillActivePopView_ui")

--#ui propertys


--#function
function MagicSkillActivePopView_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillActivePopView_ui.new()
	CustomUtility:LoadUi("MagicSkillActivePopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicSkillActivePopView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
end

function MagicSkillActivePopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillActivePopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicSkillActivePopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MagicSkillActivePopView_ui:onStarUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStarUpClick", pSender, event)
end

function MagicSkillActivePopView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function MagicSkillActivePopView_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_skill", "game.magic.skill.MagicSkillContentCell", 1, 5, "MagicSkillContentCell")
end

function MagicSkillActivePopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicSkillActivePopView_ui


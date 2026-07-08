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
local MagicSkillUpLevelPopView_ui = class("MagicSkillUpLevelPopView_ui")

--#ui propertys


--#function
function MagicSkillUpLevelPopView_ui:create(owner, viewType, paramTable)
	local ret = MagicSkillUpLevelPopView_ui.new()
	CustomUtility:LoadUi("MagicSkillUpLevelPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicSkillUpLevelPopView_ui:initLang()
end

function MagicSkillUpLevelPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicSkillUpLevelPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicSkillUpLevelPopView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MagicSkillUpLevelPopView_ui:onLevelUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLevelUpClick", pSender, event)
end

function MagicSkillUpLevelPopView_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_skill", "game.magic.skill.MagicSkillContentCell", 1, 3, "MagicSkillContentCell")
	TableViewSmoker:createView(self, "tbl_Item", "game.magic.skill.MagicSkillUpLevelCell", 0, 6, "MagicSkillUpLevelCell")
end

function MagicSkillUpLevelPopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicSkillUpLevelPopView_ui


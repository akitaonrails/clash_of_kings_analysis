----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local RacingSkillView_ui = class("RacingSkillView_ui")

--#ui propertys


--#function
function RacingSkillView_ui:create(owner, viewType, paramTable)
	local ret = RacingSkillView_ui.new()
	CustomUtility:LoadUi("RacingSkillView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function RacingSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingSkillView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RacingSkillViewCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "RacingSkillViewCell")
end

function RacingSkillView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

function RacingSkillView_ui:onStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStoreClick", pSender, event)
end

return RacingSkillView_ui


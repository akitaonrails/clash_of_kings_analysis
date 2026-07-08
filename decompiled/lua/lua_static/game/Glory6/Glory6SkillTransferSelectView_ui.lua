----------------------------
-- Author: Elex
-- Date: 2018-08-02 Thursday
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
local Glory6SkillTransferSelectView_ui = class("Glory6SkillTransferSelectView_ui")

--#ui propertys


--#function
function Glory6SkillTransferSelectView_ui:create(owner, viewType, paramTable)
	local ret = Glory6SkillTransferSelectView_ui.new()
	CustomUtility:LoadUi("Glory6SkillTransferSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Glory6SkillTransferSelectView_ui:initLang()
end

function Glory6SkillTransferSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6SkillTransferSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6SkillTransferSelectView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function Glory6SkillTransferSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Glory6.Glory6SkillTransferSelectCell", 1, 8, "Glory6SkillTransferSelectCell")
end

function Glory6SkillTransferSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Glory6SkillTransferSelectView_ui


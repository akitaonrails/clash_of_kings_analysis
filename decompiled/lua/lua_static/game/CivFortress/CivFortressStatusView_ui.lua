----------------------------
-- Author: Elex
-- Date: 2017-12-20 Wednesday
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
local CivFortressStatusView_ui = class("CivFortressStatusView_ui")

--#ui propertys


--#function
function CivFortressStatusView_ui:create(owner, viewType)
	local ret = CivFortressStatusView_ui.new()
	CustomUtility:LoadUi("CivFortressStatusView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function CivFortressStatusView_ui:initLang()
end

function CivFortressStatusView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortressStatusView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortressStatusView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.CivFortress.CivFortressStatusTypeCell", 1, 10, "CivFortressStatusTypeCell")
end

function CivFortressStatusView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivFortressStatusView_ui


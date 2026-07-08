----------------------------
-- Author: Elex
-- Date: 2026-06-29 Monday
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
local Anniversary12Tab1Cell_ui = class("Anniversary12Tab1Cell_ui")

--#ui propertys


--#function
function Anniversary12Tab1Cell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12Tab1Cell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary12BPTab1Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Anniversary12Tab1Cell_ui:initLang()
end

function Anniversary12Tab1Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12Tab1Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary12Tab1Cell_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function Anniversary12Tab1Cell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary12.bp.Anniversary12BPRewardCell", 0, 10, "Anniversary12BPRewardCell")
end

function Anniversary12Tab1Cell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Anniversary12Tab1Cell_ui


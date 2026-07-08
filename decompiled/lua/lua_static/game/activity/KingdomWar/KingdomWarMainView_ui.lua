----------------------------
-- Author: Elex
-- Date: 2019-03-27 Wednesday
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
local KingdomWarMainView_ui = class("KingdomWarMainView_ui")

--#ui propertys


--#function
function KingdomWarMainView_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomWarMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomWarMainView_ui:initLang()
end

function KingdomWarMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function KingdomWarMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell_v2", 0, 4, "FestivalActivitiesMainCell_v2")
end

function KingdomWarMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomWarMainView_ui


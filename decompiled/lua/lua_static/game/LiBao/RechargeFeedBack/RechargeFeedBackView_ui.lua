----------------------------
-- Author: Elex
-- Date: 2018-07-28 Saturday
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
local RechargeFeedBackView_ui = class("RechargeFeedBackView_ui")

--#ui propertys


--#function
function RechargeFeedBackView_ui:create(owner, viewType, paramTable)
	local ret = RechargeFeedBackView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("RechargeFeedBackView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeFeedBackView_ui:initLang()
end

function RechargeFeedBackView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeFeedBackView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeFeedBackView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function RechargeFeedBackView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.LiBao.RechargeFeedBack.RechargeFeedBackCell", 1, 5, "RechargeFeedBackCell")
end

function RechargeFeedBackView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeFeedBackView_ui


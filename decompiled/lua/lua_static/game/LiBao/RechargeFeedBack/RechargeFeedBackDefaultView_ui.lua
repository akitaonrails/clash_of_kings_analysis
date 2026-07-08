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
local RechargeFeedBackDefaultView_ui = class("RechargeFeedBackDefaultView_ui")

--#ui propertys


--#function
function RechargeFeedBackDefaultView_ui:create(owner, viewType, paramTable)
	local ret = RechargeFeedBackDefaultView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("RechargeFeedBackDefaultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeFeedBackDefaultView_ui:initLang()
end

function RechargeFeedBackDefaultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeFeedBackDefaultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeFeedBackDefaultView_ui:onClickCollectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCollectBtn", pSender, event)
end

function RechargeFeedBackDefaultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.LiBao.Lua_GoldMoreInfoCell", 1, 7, "Lua_GoldMoreInfoCell")
end

function RechargeFeedBackDefaultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeFeedBackDefaultView_ui


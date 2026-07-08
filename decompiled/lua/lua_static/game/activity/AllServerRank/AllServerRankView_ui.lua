----------------------------
-- Author: Elex
-- Date: 2018-04-26 Thursday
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
local AllServerRankView_ui = class("AllServerRankView_ui")

--#ui propertys


--#function
function AllServerRankView_ui:create(owner, viewType, paramTable)
	local ret = AllServerRankView_ui.new()
	CustomUtility:LoadUi("AllServerRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllServerRankView_ui:initLang()
end

function AllServerRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllServerRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllServerRankView_ui:onTabButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton1Click", pSender, event)
end

function AllServerRankView_ui:onTabButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton2Click", pSender, event)
end

function AllServerRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.activity.AllServerRank.AllServerRankCell", 1, 2, "AllServerRankCell")
end

function AllServerRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllServerRankView_ui


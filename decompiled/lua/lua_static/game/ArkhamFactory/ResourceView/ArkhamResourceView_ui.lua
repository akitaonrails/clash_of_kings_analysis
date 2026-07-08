----------------------------
-- Author: Elex
-- Date: 2024-02-01 Thursday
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
local ArkhamResourceView_ui = class("ArkhamResourceView_ui")

--#ui propertys


--#function
function ArkhamResourceView_ui:create(owner, viewType, paramTable)
	local ret = ArkhamResourceView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArkhamResourceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArkhamResourceView_ui:initLang()
end

function ArkhamResourceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamResourceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArkhamResourceView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.ArkhamFactory.ResourceView.ArkhamResourceCell", 1, 10, "ArkhamResourceCell")
end

function ArkhamResourceView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArkhamResourceView_ui


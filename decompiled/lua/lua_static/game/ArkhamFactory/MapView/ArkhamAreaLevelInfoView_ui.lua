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
local ArkhamAreaLevelInfoView_ui = class("ArkhamAreaLevelInfoView_ui")

--#ui propertys


--#function
function ArkhamAreaLevelInfoView_ui:create(owner, viewType, paramTable)
	local ret = ArkhamAreaLevelInfoView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("ArkhamAreaLevelInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArkhamAreaLevelInfoView_ui:initLang()
	LabelSmoker:setText(self.m_des, "ArkhamAreaLevelInfoCell")
end

function ArkhamAreaLevelInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamAreaLevelInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArkhamAreaLevelInfoView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ArkhamAreaLevelInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_levelList", "game.ArkhamFactory.MapView.ArkhamAreaLevelInfoCell", 1, 10, "ArkhamAreaLevelInfoCell")
end

function ArkhamAreaLevelInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArkhamAreaLevelInfoView_ui


----------------------------
-- Author: Elex
-- Date: 2019-11-26 Tuesday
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
local GeocentricTreasurePreview_ui = class("GeocentricTreasurePreview_ui")

--#ui propertys


--#function
function GeocentricTreasurePreview_ui:create(owner, viewType, paramTable)
	local ret = GeocentricTreasurePreview_ui.new()
	CustomUtility:LoadUi("GoldDigTreasurePreview.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GeocentricTreasurePreview_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "350405")
end

function GeocentricTreasurePreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GeocentricTreasurePreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GeocentricTreasurePreview_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function GeocentricTreasurePreview_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.activity.GeocentricTreasure.GeocentricTreasurePreviewCell", 1, 10, "GoldDigTreasurePreviewCell")
end

function GeocentricTreasurePreview_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GeocentricTreasurePreview_ui
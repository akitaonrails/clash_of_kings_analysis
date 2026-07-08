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
local GoldDigTreasurePreview_ui = class("GoldDigTreasurePreview_ui")

--#ui propertys


--#function
function GoldDigTreasurePreview_ui:create(owner, viewType, paramTable)
	local ret = GoldDigTreasurePreview_ui.new()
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

function GoldDigTreasurePreview_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "350405")
end

function GoldDigTreasurePreview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldDigTreasurePreview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldDigTreasurePreview_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function GoldDigTreasurePreview_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.activity.GoldDigTreasure.GoldDigTreasurePreviewCell", 1, 5, "GoldDigTreasurePreviewCell")
end

function GoldDigTreasurePreview_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GoldDigTreasurePreview_ui


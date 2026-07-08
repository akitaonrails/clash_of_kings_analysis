----------------------------
-- Author: Elex
-- Date: 2017-03-28 18:42:16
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
local DragonPreview_New_ui = class("DragonPreview_New_ui")

--#ui propertys


--#function
function DragonPreview_New_ui:create(owner, viewType)
	local ret = DragonPreview_New_ui.new()
	CustomUtility:LoadUi("DragonPreview_New.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function DragonPreview_New_ui:initLang()
	ButtonSmoker:setText(self.m_getBtn, "164950")
end

function DragonPreview_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonPreview_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonPreview_New_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function DragonPreview_New_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView36", "game.NewDragon.DragonPreviewCell_New", 0, 6, "DragonPreviewCell_New")
end

function DragonPreview_New_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonPreview_New_ui


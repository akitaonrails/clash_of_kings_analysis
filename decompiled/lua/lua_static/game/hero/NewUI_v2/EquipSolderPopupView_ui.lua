----------------------------
-- Author: Elex
-- Date: 2018-07-17 Tuesday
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
local EquipSolderPopupView_ui = class("EquipSolderPopupView_ui")

--#ui propertys


--#function
function EquipSolderPopupView_ui:create(owner, viewType, paramTable)
	local ret = EquipSolderPopupView_ui.new()
	CustomUtility:LoadUi("EquipSolderPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipSolderPopupView_ui:initLang()
end

function EquipSolderPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipSolderPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipSolderPopupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function EquipSolderPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.hero.NewUI_v2.EquipSolderPopupCell", 1, 5, "EquipSolderPopupCell")
end

function EquipSolderPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipSolderPopupView_ui


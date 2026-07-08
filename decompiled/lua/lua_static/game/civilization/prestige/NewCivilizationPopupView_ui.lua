----------------------------
-- Author: Elex
-- Date: 2017-12-12 Tuesday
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
local NewCivilizationPopupView_ui = class("NewCivilizationPopupView_ui")

--#ui propertys


--#function
function NewCivilizationPopupView_ui:create(owner, viewType)
	local ret = NewCivilizationPopupView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewCivilizationPopView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewCivilizationPopupView_ui:initLang()
end

function NewCivilizationPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewCivilizationPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewCivilizationPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.NewCivilizationPopupCell", 1, 4, "NewCivilizationPopupCell")
end

function NewCivilizationPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewCivilizationPopupView_ui


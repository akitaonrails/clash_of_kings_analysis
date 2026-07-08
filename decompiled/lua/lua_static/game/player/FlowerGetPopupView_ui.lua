----------------------------
-- Author: Elex
-- Date: 2018-05-04 Friday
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
local FlowerGetPopupView_ui = class("FlowerGetPopupView_ui")

--#ui propertys


--#function
function FlowerGetPopupView_ui:create(owner, viewType, paramTable)
	local ret = FlowerGetPopupView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FlowerGetPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FlowerGetPopupView_ui:initLang()
end

function FlowerGetPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerGetPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerGetPopupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FlowerGetPopupView_ui:onDetailButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailButtonClick", pSender, event)
end

function FlowerGetPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.player.FlowerGetPopupCell", 1, 10, "FlowerGetPopupCell")
end

function FlowerGetPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FlowerGetPopupView_ui


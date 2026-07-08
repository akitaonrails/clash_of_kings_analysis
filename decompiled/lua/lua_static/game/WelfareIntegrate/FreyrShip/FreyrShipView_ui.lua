----------------------------
-- Author: Elex
-- Date: 2022-03-15 Tuesday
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
local FreyrShipView_ui = class("FreyrShipView_ui")

--#ui propertys


--#function
function FreyrShipView_ui:create(owner, viewType, paramTable)
	local ret = FreyrShipView_ui.new()
	CustomUtility:LoadUi("FreyrShipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FreyrShipView_ui:initLang()
end

function FreyrShipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FreyrShipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FreyrShipView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FreyrShipView_ui:onClickBtnCrown(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCrown", pSender, event)
end

function FreyrShipView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.FreyrShip.FreyrShipCell", 1, 6, "FreyrShipCell")
end

function FreyrShipView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FreyrShipView_ui


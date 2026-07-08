----------------------------
-- Author: Elex
-- Date: 2025-05-22 Thursday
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
local HolyLandBPBuyDialog_ui = class("HolyLandBPBuyDialog_ui")

--#ui propertys


--#function
function HolyLandBPBuyDialog_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPBuyDialog_ui.new()
	CustomUtility:LoadUi("HolyLandBPBuyDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HolyLandBPBuyDialog_ui:initLang()
end

function HolyLandBPBuyDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPBuyDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBPBuyDialog_ui:onBtnSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSubClick", pSender, event)
end

function HolyLandBPBuyDialog_ui:onBtnAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAddClick", pSender, event)
end

function HolyLandBPBuyDialog_ui:onBtnBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuyClick", pSender, event)
end

function HolyLandBPBuyDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.BlessingNew.ActivityBlessingRewardCell", 0, 1, "ActivityBlessingRewardCell")
end

function HolyLandBPBuyDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HolyLandBPBuyDialog_ui


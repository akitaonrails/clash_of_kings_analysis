----------------------------
-- Author: Elex
-- Date: 2026-01-20 Tuesday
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
local SkyCityShopView1_ui = class("SkyCityShopView1_ui")

--#ui propertys


--#function
function SkyCityShopView1_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopView1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopView1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityShopView1_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
end

function SkyCityShopView1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopView1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopView1_ui:onApplyTabCick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApplyTabCick", pSender, event)
end

function SkyCityShopView1_ui:onIntegralTabCick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntegralTabCick", pSender, event)
end

function SkyCityShopView1_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function SkyCityShopView1_ui:initTableView()
	TableViewSmoker:createView(self, "m_integralList", "game.SkyCity.Shop.SkyCityShopItemCell", 1, 10, "SkyCityShopItemCell")
	TableViewSmoker:createView(self, "m_clubList", "game.SkyCity.Shop.SkyCityShopClubCell", 1, 10, "SkyCityShopClubCell")
end

function SkyCityShopView1_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityShopView1_ui


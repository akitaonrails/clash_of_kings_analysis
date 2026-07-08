----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCityShopView_ui = class("SkyCityShopView_ui")

--#ui propertys


--#function
function SkyCityShopView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityShopView_ui:initLang()
end

function SkyCityShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopView_ui:onApplyTabCick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApplyTabCick", pSender, event)
end

function SkyCityShopView_ui:onIntegralTabCick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntegralTabCick", pSender, event)
end

function SkyCityShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_clubList", "game.SkyCity.Shop.SkyCityShopClubCell", 1, 10, "SkyCityShopClubCell")
	TableViewSmoker:createView(self, "m_integralList", "game.SkyCity.Shop.SkyCityShopItemCell", 1, 10, "SkyCityShopItemCell")
end

function SkyCityShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityShopView_ui


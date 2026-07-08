----------------------------
-- Author: Elex
-- Date: 2024-08-16 Friday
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
local SkyCityShopClubInfoView_ui = class("SkyCityShopClubInfoView_ui")

--#ui propertys


--#function
function SkyCityShopClubInfoView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubInfoView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityShopClubInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityShopClubInfoView_ui:initLang()
	MarqueeSmoker:setText(self.m_celLabel1, "52802137")
	MarqueeSmoker:setText(self.m_celLabel2, "52802138")
	MarqueeSmoker:setText(self.m_celLabel3, "52802139")
end

function SkyCityShopClubInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityShopClubInfoView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityShopClubInfoView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function SkyCityShopClubInfoView_ui:onSpritesClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSpritesClick", pSender, event)
end

function SkyCityShopClubInfoView_ui:onIconsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIconsClick", pSender, event)
end

function SkyCityShopClubInfoView_ui:onUsersClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUsersClick", pSender, event)
end

function SkyCityShopClubInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_userList", "game.SkyCity.Shop.SkyCityShopClubInfoCell", 1, 20, "SkyCityShopClubInfoCell")
end

function SkyCityShopClubInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityShopClubInfoView_ui


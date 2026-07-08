----------------------------
-- Author: Elex
-- Date: 2022-07-19 Tuesday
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
local RoleInfoView_ui = class("RoleInfoView_ui")

--#ui propertys


--#function
function RoleInfoView_ui:create(owner, viewType, paramTable)
	local ret = RoleInfoView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(503, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("RoleInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleInfoView_ui:initLang()
end

function RoleInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleInfoView_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function RoleInfoView_ui:onClickInfoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtn", pSender, event)
end

function RoleInfoView_ui:onFlgBtnPressed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFlgBtnPressed", pSender, event)
end

function RoleInfoView_ui:onClickBtnAppoint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAppoint", pSender, event)
end

function RoleInfoView_ui:onClickHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroBtn", pSender, event)
end

function RoleInfoView_ui:onClickDelHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelHero", pSender, event)
end

function RoleInfoView_ui:onClickDragonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonBtn", pSender, event)
end

function RoleInfoView_ui:onClickDelDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelDragon", pSender, event)
end

function RoleInfoView_ui:onBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattle", pSender, event)
end

function RoleInfoView_ui:onAllianceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllianceClick", pSender, event)
end

function RoleInfoView_ui:onMessageClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMessageClick", pSender, event)
end

function RoleInfoView_ui:onClickChangeName(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeName", pSender, event)
end

function RoleInfoView_ui:onClickChangeSex(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeSex", pSender, event)
end

function RoleInfoView_ui:onClickChangeBanner(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeBanner", pSender, event)
end

return RoleInfoView_ui


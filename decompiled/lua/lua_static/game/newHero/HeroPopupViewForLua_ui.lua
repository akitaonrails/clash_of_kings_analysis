----------------------------
-- Author: Elex
-- Date: 2018-03-10 Saturday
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
local HeroPopupViewForLua_ui = class("HeroPopupViewForLua_ui")

--#ui propertys


--#function
function HeroPopupViewForLua_ui:create(owner, viewType)
	local ret = HeroPopupViewForLua_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("HeroViewForLua.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroPopupViewForLua_ui:initLang()
end

function HeroPopupViewForLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroPopupViewForLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroPopupViewForLua_ui:onShowBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowBtnClick", pSender, event)
end

function HeroPopupViewForLua_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function HeroPopupViewForLua_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function HeroPopupViewForLua_ui:onTouchSkillDescBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTouchSkillDescBtn", pSender, event)
end

function HeroPopupViewForLua_ui:onGetMoreBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetMoreBtnClick", pSender, event)
end

function HeroPopupViewForLua_ui:onUpgradeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeBtnClick", pSender, event)
end

function HeroPopupViewForLua_ui:initTableView()
	TableViewSmoker:createView(self, "m_heroListTableView", "game.newHero.newHeroCellForLua", 0, 10, "HeroViewCellForLua")
end

function HeroPopupViewForLua_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroPopupViewForLua_ui


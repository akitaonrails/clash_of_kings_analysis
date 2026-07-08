----------------------------
-- Author: Elex
-- Date: 2018-01-19 Friday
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
local HeroLuckDrawRewardPoolView_ui = class("HeroLuckDrawRewardPoolView_ui")

--#ui propertys


--#function
function HeroLuckDrawRewardPoolView_ui:create(owner, viewType)
	local ret = HeroLuckDrawRewardPoolView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroLuckDrawRewardPoolView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function HeroLuckDrawRewardPoolView_ui:initLang()
end

function HeroLuckDrawRewardPoolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawRewardPoolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckDrawRewardPoolView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function HeroLuckDrawRewardPoolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.LuckDraw.HeroLuckdrawRewardPoolCell", 1, 3, "HeroLuckdrawRewardPoolCell")
end

function HeroLuckDrawRewardPoolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroLuckDrawRewardPoolView_ui


----------------------------
-- Author: Elex
-- Date: 2019-10-22 Tuesday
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
local HeroGetRotateView_ui = class("HeroGetRotateView_ui")

--#ui propertys


--#function
function HeroGetRotateView_ui:create(owner, viewType, paramTable)
	local ret = HeroGetRotateView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("HeroGetRotateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroGetRotateView_ui:initLang()
end

function HeroGetRotateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGetRotateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroGetRotateView_ui:onClickQuick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuick", pSender, event)
end

function HeroGetRotateView_ui:onClickRateInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRateInfo", pSender, event)
end

function HeroGetRotateView_ui:onClickBtn_Once(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn_Once", pSender, event)
end

function HeroGetRotateView_ui:onClickBtn_Serial(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn_Serial", pSender, event)
end

function HeroGetRotateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.NewUI.HeroGetRotateCell", 1, 10, "HeroGetRotateCell")
end

function HeroGetRotateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroGetRotateView_ui


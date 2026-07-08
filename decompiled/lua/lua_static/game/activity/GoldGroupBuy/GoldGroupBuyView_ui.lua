----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local GoldGroupBuyView_ui = class("GoldGroupBuyView_ui")

--#ui propertys


--#function
function GoldGroupBuyView_ui:create(owner, viewType, paramTable)
	local ret = GoldGroupBuyView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("GoldGroupBuyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GoldGroupBuyView_ui:initLang()
end

function GoldGroupBuyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldGroupBuyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldGroupBuyView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function GoldGroupBuyView_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

function GoldGroupBuyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.GoldGroupBuy.GoldGroupBuyCell", 1, 4, "GoldGroupBuyCell")
end

function GoldGroupBuyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GoldGroupBuyView_ui


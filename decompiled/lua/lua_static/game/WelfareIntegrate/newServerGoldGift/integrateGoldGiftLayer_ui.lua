----------------------------
-- Author: Elex
-- Date: 2019-09-30 Monday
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
local integrateGoldGiftLayer_ui = class("integrateGoldGiftLayer_ui")

--#ui propertys


--#function
function integrateGoldGiftLayer_ui:create(owner, viewType, paramTable)
	local ret = integrateGoldGiftLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("integrateGoldGiftLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateGoldGiftLayer_ui:initLang()
	LabelSmoker:setText(self.m_awardLabel, "660062")
	LabelSmoker:setText(self.m_boughtLabel, "9440329")
	LabelSmoker:setText(self.m_Label, "350317")
	LabelSmoker:setText(self.m_titleLabel, "350357")
end

function integrateGoldGiftLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGoldGiftLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGoldGiftLayer_ui:onControlButton45(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton45", pSender, event)
end

function integrateGoldGiftLayer_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function integrateGoldGiftLayer_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftCell", 0, 5, "integrateGoldGiftCell")
end

function integrateGoldGiftLayer_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateGoldGiftLayer_ui


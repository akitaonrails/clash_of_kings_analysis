----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local NewServerChargeView_ui = class("NewServerChargeView_ui")

--#ui propertys


--#function
function NewServerChargeView_ui:create(owner, viewType, paramTable)
	local ret = NewServerChargeView_ui.new()
	CustomUtility:LoadUi("NewServerChargeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewServerChargeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "351394")
	LabelSmoker:setText(self.m_text1, "351395")
	LabelSmoker:setText(self.m_text2, "351395")
end

function NewServerChargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerChargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewServerChargeView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function NewServerChargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.activity.NewServerCharge.NewServerChargeCell", 1, 6, "NewServerChargeCell")
end

function NewServerChargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewServerChargeView_ui


----------------------------
-- Author: Elex
-- Date: 2018-03-14 Wednesday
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
local NewKingdomWarView_v2_ui = class("NewKingdomWarView_v2_ui")

--#ui propertys


--#function
function NewKingdomWarView_v2_ui:create(owner, viewType)
	local ret = NewKingdomWarView_v2_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewKingdomWarView_v2.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewKingdomWarView_v2_ui:initLang()
end

function NewKingdomWarView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewKingdomWarView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewKingdomWarView_v2_ui:onTabButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton1Click", pSender, event)
end

function NewKingdomWarView_v2_ui:onTabButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton2Click", pSender, event)
end

function NewKingdomWarView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewKingdomWar.NewKingdomWarCell_v2", 1, 20, "NewKingdomWarCell_v2")
end

function NewKingdomWarView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewKingdomWarView_v2_ui


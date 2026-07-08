----------------------------
-- Author: Elex
-- Date: 2019-10-21 Monday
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
local KingdomWarDiceView_ui = class("KingdomWarDiceView_ui")

--#ui propertys


--#function
function KingdomWarDiceView_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDiceView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("KingdomWarDiceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomWarDiceView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF88, "550086")
end

function KingdomWarDiceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDiceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarDiceView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function KingdomWarDiceView_ui:onClickGift(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGift", pSender, event)
end

function KingdomWarDiceView_ui:onClickthrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickthrow", pSender, event)
end

function KingdomWarDiceView_ui:onClickDouble(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDouble", pSender, event)
end

function KingdomWarDiceView_ui:onControlButton103(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton103", pSender, event)
end

function KingdomWarDiceView_ui:onControlButton113(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton113", pSender, event)
end

function KingdomWarDiceView_ui:initTableView()
	TableViewSmoker:createView(self, "m_taskList", "game.activity.KingdomWar.KingdomWarDiceTaskCell", 1, 6, "KingdomWarDiceTaskCell")
end

function KingdomWarDiceView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomWarDiceView_ui


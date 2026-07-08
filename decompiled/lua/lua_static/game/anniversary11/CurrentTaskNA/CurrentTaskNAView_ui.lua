----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local CurrentTaskNAView_ui = class("CurrentTaskNAView_ui")

--#ui propertys


--#function
function CurrentTaskNAView_ui:create(owner, viewType, paramTable)
	local ret = CurrentTaskNAView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("CurrentTaskNAView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CurrentTaskNAView_ui:initLang()
end

function CurrentTaskNAView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CurrentTaskNAView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CurrentTaskNAView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskNAView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskNAView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskNAView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskNAView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function CurrentTaskNAView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function CurrentTaskNAView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.CurrentTaskNA.CurrentTaskNACell", 1, 4, "CurrentTaskNACell")
end

function CurrentTaskNAView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CurrentTaskNAView_ui


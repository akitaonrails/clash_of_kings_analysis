----------------------------
-- Author: Elex
-- Date: 2020-08-26 Wednesday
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
local DispatchView_ui = class("DispatchView_ui")

--#ui propertys


--#function
function DispatchView_ui:create(owner, viewType, paramTable)
	local ret = DispatchView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("WorldCraftDispatchView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DispatchView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000822")
	ButtonSmoker:setText(self.m_historyBtn, "110110")
	ButtonSmoker:setText(self.m_introBtn, "108730")
end

function DispatchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DispatchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DispatchView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function DispatchView_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

function DispatchView_ui:onClickIntro(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntro", pSender, event)
end

function DispatchView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.DispatchCell", 1, 4, "WorldCraftDispatchCell")
end

function DispatchView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DispatchView_ui


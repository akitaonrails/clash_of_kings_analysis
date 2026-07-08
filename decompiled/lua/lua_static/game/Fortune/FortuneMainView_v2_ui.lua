----------------------------
-- Author: Elex
-- Date: 2020-03-11 Wednesday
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
local FortuneMainView_v2_ui = class("FortuneMainView_v2_ui")

--#ui propertys


--#function
function FortuneMainView_v2_ui:create(owner, viewType, paramTable)
	local ret = FortuneMainView_v2_ui.new()
	CustomUtility:LoadUi("FortuneMainView_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FortuneMainView_v2_ui:initLang()
	LabelSmoker:setText(self.m_tab_title1, "102319")
	LabelSmoker:setText(self.m_tab_title2, "134000")
end

function FortuneMainView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortuneMainView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortuneMainView_v2_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FortuneMainView_v2_ui:onControlButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton1", pSender, event)
end

function FortuneMainView_v2_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function FortuneMainView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Fortune.FortuneMainCell", 1, 4, "FortuneMainCell")
end

function FortuneMainView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FortuneMainView_v2_ui


----------------------------
-- Author: Elex
-- Date: 2019-09-03 Tuesday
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
local FortuneMainView_ui = class("FortuneMainView_ui")

--#ui propertys


--#function
function FortuneMainView_ui:create(owner, viewType, paramTable)
	local ret = FortuneMainView_ui.new()
	CustomUtility:LoadUi("FortuneMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FortuneMainView_ui:initLang()
end

function FortuneMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortuneMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortuneMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FortuneMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Fortune.FortuneMainCell", 1, 4, "FortuneMainCell")
end

function FortuneMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FortuneMainView_ui


----------------------------
-- Author: Elex
-- Date: 2018-11-09 Friday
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
local OneKeyBuffSelectView_ui = class("OneKeyBuffSelectView_ui")

--#ui propertys


--#function
function OneKeyBuffSelectView_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffSelectView_ui.new()
	CustomUtility:LoadUi("OneKeyBuffSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OneKeyBuffSelectView_ui:initLang()
end

function OneKeyBuffSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffSelectView_ui:onClickBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackBtn", pSender, event)
end

function OneKeyBuffSelectView_ui:onClickCJYtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCJYtn", pSender, event)
end

function OneKeyBuffSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.OneKeyBuff.OneKeyBuffSelectCell", 1, 10, "OneKeyBuffSelectCell")
end

function OneKeyBuffSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OneKeyBuffSelectView_ui


----------------------------
-- Author: Elex
-- Date: 2020-04-07 Tuesday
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
local OneKeyBuffMainView_ui = class("OneKeyBuffMainView_ui")

--#ui propertys


--#function
function OneKeyBuffMainView_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffMainView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("OneKeyBuffMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OneKeyBuffMainView_ui:initLang()
end

function OneKeyBuffMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffMainView_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

function OneKeyBuffMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.OneKeyBuff.OneKeyBuffMainCell", 1, 2, "OneKeyBuffMainCell")
end

function OneKeyBuffMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OneKeyBuffMainView_ui


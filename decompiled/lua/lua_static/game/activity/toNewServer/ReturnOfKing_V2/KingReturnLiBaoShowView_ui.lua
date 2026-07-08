----------------------------
-- Author: Elex
-- Date: 2019-04-19 Friday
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
local KingReturnLiBaoShowView_ui = class("KingReturnLiBaoShowView_ui")

--#ui propertys


--#function
function KingReturnLiBaoShowView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLiBaoShowView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("KingReturnLiBaoShowView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnLiBaoShowView_ui:initLang()
end

function KingReturnLiBaoShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLiBaoShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLiBaoShowView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function KingReturnLiBaoShowView_ui:onClickCommonCostBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCommonCostBtn", pSender, event)
end

function KingReturnLiBaoShowView_ui:onClickEventBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEventBtn", pSender, event)
end

function KingReturnLiBaoShowView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoCell", 1, 11, "KingReturnLiBaoShowCell")
end

function KingReturnLiBaoShowView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnLiBaoShowView_ui


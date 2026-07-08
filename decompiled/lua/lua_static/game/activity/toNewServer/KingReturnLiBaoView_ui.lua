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
local KingReturnLiBaoView_ui = class("KingReturnLiBaoView_ui")

--#ui propertys


--#function
function KingReturnLiBaoView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLiBaoView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("KingReturnLiBaoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnLiBaoView_ui:initLang()
end

function KingReturnLiBaoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLiBaoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLiBaoView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function KingReturnLiBaoView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function KingReturnLiBaoView_ui:onClickEventBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEventBtn", pSender, event)
end

function KingReturnLiBaoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoCell", 1, 11, "KingReturnLiBaoShowCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoCell", 1, 11, "KingReturnLiBaoShowCell")
end

function KingReturnLiBaoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnLiBaoView_ui


----------------------------
-- Author: Elex
-- Date: 2019-12-17 Tuesday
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
local TiandaoBoxView_ui = class("TiandaoBoxView_ui")

--#ui propertys


--#function
function TiandaoBoxView_ui:create(owner, viewType, paramTable)
	local ret = TiandaoBoxView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TiandaoBoxView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TiandaoBoxView_ui:initLang()
end

function TiandaoBoxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TiandaoBoxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TiandaoBoxView_ui:onClickBoxImage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxImage", pSender, event)
end

function TiandaoBoxView_ui:onUpgradeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeButtonClick", pSender, event)
end

function TiandaoBoxView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function TiandaoBoxView_ui:onClickBtnDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDesc", pSender, event)
end

function TiandaoBoxView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.tiandaoBox.TiandaoBoxCell", 1, 6, "TiandaoBoxCell")
end

function TiandaoBoxView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TiandaoBoxView_ui


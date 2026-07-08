----------------------------
-- Author: Elex
-- Date: 2018-12-29 Saturday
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
local AllStoreShenJiView_ui = class("AllStoreShenJiView_ui")

--#ui propertys


--#function
function AllStoreShenJiView_ui:create(owner, viewType, paramTable)
	local ret = AllStoreShenJiView_ui.new()
	CustomUtility:LoadUi("AllStoreShenJiView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllStoreShenJiView_ui:initLang()
end

function AllStoreShenJiView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreShenJiView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreShenJiView_ui:onGetPointBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPointBtnClick", pSender, event)
end

function AllStoreShenJiView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.shop.shenJiShop.AllStoreShenJiCell", 1, 6, "AllStoreShenJiCell")
end

function AllStoreShenJiView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllStoreShenJiView_ui


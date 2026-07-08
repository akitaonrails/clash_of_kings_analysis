----------------------------
-- Author: Elex
-- Date: 2019-06-26 Wednesday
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
local AllysTransferView_ui = class("AllysTransferView_ui")

--#ui propertys


--#function
function AllysTransferView_ui:create(owner, viewType, paramTable)
	local ret = AllysTransferView_ui.new()
	CustomUtility:LoadUi("AllysTransferView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllysTransferView_ui:initLang()
end

function AllysTransferView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllysTransferView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllysTransferView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.CommonPopup.ChangeServer.AllysTransferCell", 1, 4, "AllysTransferCell")
end

function AllysTransferView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllysTransferView_ui


----------------------------
-- Author: Elex
-- Date: 2019-02-13 Wednesday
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
local SakuraTreeDetailView_ui = class("SakuraTreeDetailView_ui")

--#ui propertys


--#function
function SakuraTreeDetailView_ui:create(owner, viewType, paramTable)
	local ret = SakuraTreeDetailView_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SakuraTreeDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SakuraTreeDetailView_ui:initLang()
end

function SakuraTreeDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SakuraTreeDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SakuraTreeDetailView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function SakuraTreeDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.SakuraTree.SakuraTreeDetailCell", 1, 4, "SakuraTreeDetailCell")
end

function SakuraTreeDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SakuraTreeDetailView_ui


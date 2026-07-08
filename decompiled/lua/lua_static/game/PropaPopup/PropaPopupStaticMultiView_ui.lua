----------------------------
-- Author: Elex
-- Date: 2019-08-05 Monday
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
local PropaPopupStaticMultiView_ui = class("PropaPopupStaticMultiView_ui")

--#ui propertys


--#function
function PropaPopupStaticMultiView_ui:create(owner, viewType, paramTable)
	local ret = PropaPopupStaticMultiView_ui.new()
	CustomUtility:DoRes(209, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PropaPopupStaticMultiView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function PropaPopupStaticMultiView_ui:initLang()
end

function PropaPopupStaticMultiView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropaPopupStaticMultiView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropaPopupStaticMultiView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function PropaPopupStaticMultiView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PropaPopupStaticMultiView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.PropaPopup.PropaPopupStaticMultiCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "PropaPopupStaticMultiCell")
end

function PropaPopupStaticMultiView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PropaPopupStaticMultiView_ui


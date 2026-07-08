-- @Author: tangwen
-- @Date:   2019-06-06 14:03:05
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-14 11:50:39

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
local AllianceCheckView_ui = class("AllianceCheckView_ui")

--#ui propertys


--#function
function AllianceCheckView_ui:create(owner, viewType, paramTable)
	local ret = AllianceCheckView_ui.new()
	CustomUtility:LoadUi("AllianceFlagView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initTableView()
	return ret
end

function AllianceCheckView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceCheckView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceCheckView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function AllianceCheckView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.alliance.AllianceFlag.AllianceCheckViewCell", cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 4, "AllianceCheckViewCell")
end

function AllianceCheckView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

function AllianceCheckView_ui:onCancleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancleClick", pSender, event)
end

function AllianceCheckView_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

return AllianceCheckView_ui


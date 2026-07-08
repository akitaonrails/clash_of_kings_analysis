-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:59:11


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
local MasterArcherView_ui = class("MasterArcherView_ui")

--#ui propertys


--#function
function MasterArcherView_ui:create(owner, viewType, paramTable)
	local ret = MasterArcherView_ui.new()
	CustomUtility:LoadUi("MasterArcherView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function MasterArcherView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MasterArcherView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MasterArcherView_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function MasterArcherView_ui:onFolderClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFolderClick", pSender, event)
end

function MasterArcherView_ui:onShoot1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShoot1", pSender, event)
end

function MasterArcherView_ui:onShoot10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShoot10", pSender, event)
end

function MasterArcherView_ui:onShopClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopClick", pSender, event)
end

function MasterArcherView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function MasterArcherView_ui:onClickBtnAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAd", pSender, event)
end

return MasterArcherView_ui


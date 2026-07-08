----------------------------
-- Author: Elex
-- Date: 2024-05-20 Monday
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
local BlindBoxOpenNewView_ui = class("BlindBoxOpenNewView_ui")

--#ui propertys


--#function
function BlindBoxOpenNewView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxOpenNewView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BlindBoxOpenNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BlindBoxOpenNewView_ui:initLang()
	LabelSmoker:setText(self.m_lb2, "9461749")
	LabelSmoker:setText(self.m_lbText, "9461788")
	LabelSmoker:setText(self.lb1, "9461752")
	ButtonSmoker:setText(self.m_btnOpen, "9461796")
	ButtonSmoker:setText(self.m_btnShare, "9461751")
end

function BlindBoxOpenNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxOpenNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxOpenNewView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxOpenNewView_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

function BlindBoxOpenNewView_ui:onClickAtlas(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAtlas", pSender, event)
end

function BlindBoxOpenNewView_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function BlindBoxOpenNewView_ui:onClickNowOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNowOpen", pSender, event)
end

function BlindBoxOpenNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.BlindBox.BlindBoxAvatarCell", 0, 10, "BlindBoxAvatarCell")
end

function BlindBoxOpenNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BlindBoxOpenNewView_ui


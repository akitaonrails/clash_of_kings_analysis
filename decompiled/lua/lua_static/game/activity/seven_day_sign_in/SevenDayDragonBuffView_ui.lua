----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local SevenDayDragonBuffView_ui = class("SevenDayDragonBuffView_ui")

--#ui propertys


--#function
function SevenDayDragonBuffView_ui:create(owner, viewType, paramTable)
	local ret = SevenDayDragonBuffView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SevenDayDragonBuffView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SevenDayDragonBuffView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "164820")
	LabelSmoker:setText(self.m_lblTitle2, "190000")
	LabelSmoker:setText(self.m_lblTitle3, "4200148")
	-- m_titleTxt 为当前龙名称，由 SevenDayDragonBuffView:initView 根据 baseId 设置
end

function SevenDayDragonBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayDragonBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDayDragonBuffView_ui:onInfoClick(pSender, event)
	-- CCB 可能仍绑定该 selector；无规则/说明设计，仅占位避免未实现回调
end

function SevenDayDragonBuffView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function SevenDayDragonBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableInfo", "game.NewDragon.NewDragon_V2.DragonBuffCell", 1, 5, "DragonBuffCell")
end

function SevenDayDragonBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SevenDayDragonBuffView_ui


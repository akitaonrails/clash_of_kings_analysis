-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 礼包页
local FlopGiftLibao = class("FlopGiftLibao", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function FlopGiftLibao:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftLibao.ccbi",0,viewSize,true)
    self:initView(params)
end

function FlopGiftLibao:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function FlopGiftLibao:initView(params)
    if table.isNilOrEmpty(params) then
        return
    end
    self.m_data = params.data
    self:initTableView()
	self:getMgrIns():getEvent('updateView'):add(self.updateView,self)
    self:updateView(params.data)
end

function FlopGiftLibao:updateView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self:setTableViewDataSource("m_contentTable", self.m_data.exchangeArray)
end

function FlopGiftLibao:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.FlopGift.FlopGiftLibaoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "FlopGiftLibaoCell")
end

function FlopGiftLibao:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FlopGiftLibao:onCleanup()
	self:getMgrIns():getEvent('updateView'):remove(self.updateView,self)
end

return FlopGiftLibao
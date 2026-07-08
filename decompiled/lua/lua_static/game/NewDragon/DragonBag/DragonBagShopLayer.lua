-- @Author:fenghaibin 
-- @Date: 2022-07-11
-- @Description: 新龙背包商店layer
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DragonBagShopLayer = class("DragonBagShopLayer", function() 
    return cc.Layer:create() 
end)

function DragonBagShopLayer:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonBagShopLayer.ccbi",0,param.viewSize,true)
	self:initView(param)
end

function DragonBagShopLayer:initView(param)
    self:initTableView()
    self:refreshView(param)
end

function DragonBagShopLayer:refreshView(param)
	if not table.isNilOrEmpty( param.data ) then
		self.m_data = param.data
        local offset = self.ui.m_contentTable:getContentOffset()
        self:setTableViewDataSource("m_contentTable", self.m_data)
        if not self.m_hadInitTableView then
            self.m_hadInitTableView = true
        else
            self.ui.m_contentTable:setContentOffset(offset)
        end  
	end
end

function DragonBagShopLayer:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.NewDragon.DragonBag.DragonBagShopCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "FestivalStoreCell")
end

function DragonBagShopLayer:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return DragonBagShopLayer
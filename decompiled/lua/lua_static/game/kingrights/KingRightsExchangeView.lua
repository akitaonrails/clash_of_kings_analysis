---国王大厅 兑换物资 界面

local KingRightsExchangeView = class("KingRightsExchangeView",PopupBaseView)

function KingRightsExchangeView:create( )
    local view = KingRightsExchangeView.new()
    Drequire("game.kingrights.KingRightsExchangeView_ui"):create(view, 0)
 
    if view:initView() then
        return view
    end
end

function KingRightsExchangeView:initView( )
    --读取商店表数据
    self.data ={}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("kingdomshop")
    local index = 1
    local xmlTbl = {}
    for key, value in pairs(xmlData) do
        local data = {}
        data.id = value.id
        data.itemId = value.item_id
        data.cost = tonumber(value.value)
        data.num = tonumber(0)
        data.reqExchange = function (id,num,callback)
            local ctrl =  require("game.kingrights.KingRightsController").getInstance()
            ctrl:reqSkillShopBuy(id,num,callback)
        end
      
        table.insert(xmlTbl,data)
    end
    table.sort(xmlTbl,function (a,b)
        -- body
        return a.cost < b.cost
    end)
    for i, v in ipairs(xmlTbl) do
       index = math.floor((i - 1)/3) + 1
        if not  self.data[index] then
            self.data[index] = {}
        end
        table.insert( self.data[index],v)
    end
    
    self.ui.m_noMSG:setVisible(next(self.data) ~= nil and #self.data > 0)
   
    self.ui:setTableViewDataSource("m_listView",  self.data)

    self:refreshView()
    return true
end

function KingRightsExchangeView:onEnter( )
  
    self:setTitleName(getLang("146376"));
    registerScriptObserver(self, self.refreshView, "msg_kingdom_yinbigongxian") 
end

function KingRightsExchangeView:onExit( )
   
     unregisterScriptObserver(self, "msg_kingdom_yinbigongxian") 
end

function KingRightsExchangeView:refreshView( )
    local playerInfo = GlobalData:call("getPlayerInfo")
    local yinBiGongXian =  playerInfo:getProperty("yinBiGongXian")
    self.ui.m_pointNumLabel:setString(CC_CMDITOA(yinBiGongXian))
end

function KingRightsExchangeView:onTipBtnClick( )
    local view = TipsView:call("create", getLang("146390"))
    PopupViewController:addPopupView(view)
end

return KingRightsExchangeView
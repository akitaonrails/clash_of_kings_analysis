local superClass = require("game.LiBao.RechargeFeedBack.RechargeFeedBackView")
local RechargeFeedBackLuatblView = class("RechargeFeedBackLuatblView", superClass)

function RechargeFeedBackLuatblView:checkResOk()
    return DynamicResourceController2:call("checkDynamicResource", "RechargeFeedBack_face")
end

function RechargeFeedBackLuatblView.create(data)
    -- body
    local view = RechargeFeedBackLuatblView.new()
    local result = view:checkResOk()
    if not result then
        dump( " RechargeFeedBackLuatblView checkResOk failed ~~~~~~")
        return nil
    end
    CCLoadSprite:call("loadDynamicResourceByName", "RechargeFeedBack_face")

    Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function RechargeFeedBackLuatblView:initView(data)
    data.gold_doller = data.gold_doller or ''
    self.m_data = data

    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    -- 初始化数据
    local selfSize = self.ui.m_belowNode:getContentSize()
    -- dump("selfSize width:"..selfSize.width.." height:"..selfSize.height)

    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local realSize = cc.Director:getInstance():getIFWinSize()
    if m_bIsPad then
        realSize = CCSize(realSize.width/2.4, realSize.height/2.4)
    end

    local scaleNum = realSize.height / selfSize.height
    -- dump(scaleNum, " scaleNum is: ")
    self.ui.m_belowNode:setScale(scaleNum)
    self.ui.m_fireSprite:setScaleX(2/scaleNum)

    self:registerTouchFuncs()

    self:initViewData()
    self:initSpine()
    -- self:initDataView()
    return true 
end

function RechargeFeedBackLuatblView:initDataView()
     -- 基本信息描述滑动
     local tbl = self:getRewardItemList(self.m_data.reward)
     for i, data in pairs(tbl) do
        data.parent = self.ui.m_listNode
     end

     local tmp = {}
     for k,v in pairs(tbl) do 
        table.insert(tmp,1,v)
     end
     tbl = tmp
     self.dataTbl = tbl
     self.ui:setTableViewDataSource("m_listTableView", tbl)
     self:setAutoMoveToBottomTimer(true)
     self:addBuyLibaoCountInfo()
end

return RechargeFeedBackLuatblView
 
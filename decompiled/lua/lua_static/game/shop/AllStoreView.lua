local AllStoreView = class("AllStoreView",
    function()
        return PopupBaseView:create()
    end
)
AllStoreView.__index = AllStoreView

-- 商店对应界面
local objView = {
    ["20"] = "game.shop.civilizationShop.AllStoreCivilizationView", --文明积分商店
    ["18"] = "game.shop.dragonShop.AllStoreDragonView",             --龙商店
    ["17"] = "game.shop.shenJiShop.AllStoreShenJiView",             --神迹商店
    ["26"] = "game.shop.shaLuShop.AllStoreShaLuView",               --杀戮商店
    ["25"] = "game.shop.treasureShop.AllStoreTreasureView",         --秘境商店
    ["13"] = "game.shop.svipShop.AllStoreSVipView",                 --SVIP商店
    ["28"] = "game.shop.monthCoinShop.AllStoreMonthCoinView",       --月卡代币商店
    ["114"] = "game.knightActivity.mall.KnightActStoreView",        --骑士大厅荣誉商店
    ["116"] = "game.shop.heroShop.AllStoreHeroShopView",       --月卡代币商店
    ["140"] = "game.shop.stampShop.AllStoreStampView",              --印记商店
}

-- 商店对应图标
local objIcon = {
    ["20"] = "hei_an_ji_yuan.png",
    ["18"] = "long_shop.png",
    ["17"] = "sheng_ji_shop.png",
    ["26"] = "sha_lu_shop.png",
    ["25"] = "all_store_treasure.png",
    ["13"] = "all_store_svip.png",
    ["28"] = "all_store_month.png",
    ["114"] = "all_store_knight.png",
    ["116"] = "all_store_hero.png",
    ["140"] = "all_store_stamp.png",
}

function AllStoreView:create(isCardJoin)
    -- dump("AllStoreView:create+++")
    local view = AllStoreView.new()
    GlobalDataCtr.LoadLayerByCokPayment("game.shop.AllStoreView_ui",view,3,GlobalDataCtr.getContentSizeByCokPayment(view),75,"m_RootNode")
    GlobalDataCtr.setViewCokPaymentNoConsize(true)
    if view:initView(isCardJoin) then
        return view
    end
    return ret
end

function AllStoreView:initView(isCardJoin)
    -- dump("AllStoreView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    CCLoadSprite:call("loadDynamicResourceByName", "AllStore_face")
    if self:init(true, 0) == false then
        dump("AllStoreView init error")
        return false
    end

    self.isCardJoin = isCardJoin or false
    self:registerTouchFuncs()
    self:setHDPanelFlag(true)
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    self:initHeadTableView()
    return true
end

function AllStoreView:onEnter()
end

function AllStoreView:onExit()
end

function AllStoreView:onCleanup()
    -- if  self.isCardJoin then 
    --     UiCompoentControoller.layer:setBullionPaymentTittleView(true)
    -- end 
    GlobalDataCtr.setViewCokPaymentNoConsize(false)
end 
function AllStoreView:onTouchBegan(x, y)
    return true
end

function AllStoreView:onTouchMoved(x, y)

end

function AllStoreView:onTouchEnded(x, y)

end

function AllStoreView:initHeadTableView()
    -- dump("AllStoreView:initHeadTableView+++")
-- {
--     "dialog"      = "9440133"    语言名
--     "function_on" = "0"          开关
--     "id"          = "89900"      
--     "show"        = "8"          排序值
--     "type"        = "10"         商店类型
-- }
    local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("mall_integration")
    -- dump(xmlDataRule, "xmlDataRule is: ")

    local ctrlTbl = {}
    for i, data in pairs(xmlDataRule) do
        local shopType = (data.type)
        local num = #ctrlTbl+1
        local tbl = {}
        if objView[shopType] and data.function_on == "1" then
            tbl = {
                shopType = shopType,
                title = data.title,
                dialog = data.dialog,
                show = tonumber(data.show),
                file = objView[shopType],
                icon = objIcon[shopType],
                beSelect = false,
            }
            if shopType == "20" then
                local civilType = CivilizationController:getCivilizationType()
                tbl.icon = self:getCivilIcon(civilType)
            end
            if shopType == "25" and ActivityController.getInstance():isActivityOpenWithTime("57259") == false then
                tbl.locked = true
                tbl.icon = "img_lock.png"
                tbl.show = -9998
                tbl.beSelect = false
            end
        else
            tbl = {
                      locked = true,
                      dialog = "146337", 
                      show = -9999,
                      icon = "img_lock.png",
                      beSelect = false,
                  }
            
        end
        if tbl.shopType and tbl.shopType == "26" and (not CCCommonUtilsForLua:isFunOpenByKey("war_trial_shop")) then 
            --do not add...
        elseif tbl.shopType and tbl.shopType == "28" and (not CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level")) then 
        
        elseif tbl.shopType and tbl.shopType == "114" and 
            (not CCLoadSprite:call("loadDynamicResourceByName", "KnightActivity")) and
            (not CCCommonUtilsForLua:isFunOpenByKey("knight_arena_mall")) then 

        else
            ctrlTbl[num] = tbl
        end
    end

    self.curSelectIndex = nil
    self.curLayer = nil
    self.ctrlTbl = ctrlTbl

    table.sort(self.ctrlTbl, function(a,b)
            return a.show > b.show
        end)

    for i, data in pairs(self.ctrlTbl) do
        data.index = i
    end

    -- dump(self.ctrlTbl, "self.ctrlTbl is: ")
    self.ui:setTableViewDataSource("m_iconListTableView", self.ctrlTbl)

    local cell = self.ui.m_iconListTableView:cellAtIndex(0)
    if cell then
        self:tableCellTouched(self.ui.m_iconListTableView, cell)
    end

end

function AllStoreView:getCivilIcon( civilType )
    -- 取文明类型 1、黑暗纪元 3、幕府时代 2、维京文明
    local icon = ""
    if civilType == 1 then 
        icon = "hei_an_ji_yuan.png"
    elseif civilType == 2 then 
        icon = "wei_jing_civil.png"
    elseif civilType == 3 then 
        icon = "mu_fu_shi_dai.png"
    end
    return icon
end


function AllStoreView:setCurrentPage( shopType )
    local cellIndex = -1
    if self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.shopType == shopType then 
                cellIndex = k - 1
                break
            end
        end
    end
    dump(cellIndex,"cellIndex333+++")
    if cellIndex > 0 then 
        if cellIndex >= 4 then
             self.ui.m_iconListTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
        end
        local cell = self.ui.m_iconListTableView:cellAtIndex(cellIndex)
        if cell then 
            self:tableCellTouched(self.ui.m_iconListTableView, cell)
        end
    end
end

function AllStoreView:tableCellTouched(tab, cell)
    local curInfo = cell:getDataInfo()
    if not curInfo or curInfo.beSelect then
        return
    end

    if curInfo.locked == true then 
        return
    end

    if self.curSelectIndex and self.ctrlTbl[self.curSelectIndex] then
        local oldCell = tab:cellAtIndex(self.curSelectIndex - 1)
        self.ctrlTbl[self.curSelectIndex].beSelect = false
        if oldCell then
            oldCell:setSelectState(false)
        end
    end
    self.curSelectIndex = curInfo.index

    if self.curLayer then
        self.curLayer:removeFromParent()
        self.curLayer = nil
    end
    cell:setSelectState(true)

    local curFile = Drequire(curInfo.file)
    if curFile then
        self.curLayer = curFile:create(self.contentViewSize)
        if self.curLayer then
            self.ui.m_contentNode:addChild(self.curLayer)
        else
            dump("error:fail to crate layer+++")
            LuaController:flyHint("", "", getLang("146337"))
        end
    else
        dump("error:fail to load file+++"..curFile.file)
        LuaController:flyHint("", "", getLang("146337"))
    end
    local titleId = curInfo.dialog
    if string.isNilOrEmpty(curInfo.title) == false then
        titleId = curInfo.title
    end
    self.ui.m_titleTxt:setString(getLang(titleId))
end


return AllStoreView


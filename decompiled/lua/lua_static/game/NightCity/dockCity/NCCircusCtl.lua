--永夜马戏团 控制
local NCCircusCtl = class("NCCircusCtl")
local _NCCircusInstance = nil
local NCCIRCUS_NEW_LIBAO = "NCCIRCUS_NEW_LIBAO"
function NCCircusCtl.getInstance()
    if not _NCCircusInstance then
        _NCCircusInstance = NCCircusCtl.new()
    end
    return _NCCircusInstance
end
function NCCircusCtl:ctor()
  
end

function NCCircusCtl:reqData()
    utils.requestServer( 'night_circus.data', 
    {}, nil, function ( tbl )
    --dump(tbl,"NCCircusCtlreqData-----",10)
    self.data = tbl
    self:getEvent('NCCircusCtl_refresh'):emit()
    end ,nil)
end
function NCCircusCtl:reqBuy(uuid,index)
    utils.requestServer( 'night_circus.buy', 
    {{"uuid",CCString:create(uuid)}}, nil, function ( tbl )
   
    if self.data.goodsArray[index] then
        self.data.goodsArray[index].buyTimes = 1
    end
    self:refreshTool(tbl)
    self:getEvent('NCCircusCtl_refresh'):emit()
    end ,nil)
end
function NCCircusCtl:reqRefresh()
    utils.requestServer( 'night_circus.refresh', 
    {}, nil, function ( tbl )
        --dump(tbl,"NCCircusCtlreqRefresh-----",10)
        self.data.goodsArray = tbl.goodsArr
        self.data.curNum =  math.min(tonumber(self.data.curNum) + 1,tonumber(self.data.refreshLimit))
        self:refreshTool(tbl)
        self:getEvent('NCCircusCtl_refresh'):emit()
    end ,nil)
end
function NCCircusCtl:refreshTool(tbl)
    --扣道具
    if tbl.currObj then
        local info = ToolController:call("getToolInfoByIdForLua",atoi(tbl.currObj.itemId))
        if info then
            info:call("setCNT",tonumber(tbl.currObj.count))
        end
    end
    if tbl.goodsObj then
        ToolController:call("addTool", atoi(tbl.goodsObj.itemId), atoi(tbl.goodsObj.count),tbl.uuid) 
    end
end
function NCCircusCtl:getPrice(goods)
   local price = tonumber(goods.numPrice) * tonumber(goods.itemNum) 
   return price
end
function NCCircusCtl:setMoneyIcon(type,id,node,size)
    node:removeAllChildren()
    
    if type == "1" then
        local spr = CCLoadSprite:createSprite("ui_gold.png")
        node:addChild(spr)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, size or 60, true)
    elseif type == "3" then
        LibaoCommonFunc.createItemInfoShow({type = 0,itemId = id}, node, size or 76, nil, nil, nil, true)
        node:getChildByTag(GOODS_BG_TAG):setVisible(false)
    end
end
function NCCircusCtl:getHaveMoney(type,id)
    if type == "1" then
        return GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")
    elseif type == "3"then
         return getToolCount(id)
    end
end
function NCCircusCtl:getIsGoodsSelOut(goods)
    return tonumber(goods.buyTimes)> 0
end
function NCCircusCtl:isCostEnough(moneyType,id,price)
    local count = self:getHaveMoney(moneyType,id)
    local need = tonumber(price) 
    local isEnough = count >= need
    if  isEnough then
        return isEnough
    end
    if moneyType == "3" then
        --道具
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(id)
        if view then
            PopupViewController:addPopupView(view)
        else
            LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
        end
    elseif moneyType == "1" then
        YesNoDialog:call("gotoPayTips")
    end
    return isEnough
end
function NCCircusCtl:getLibao()
    local libaoData = LiBaoController.getInstance():getExchangeListByShowType("385")
    return libaoData
end
function NCCircusCtl:isHaveNewLibao(isSaveValue)
    local libaoData = self:getLibao()
    if table.isNilOrEmpty(libaoData) then
        return false
    end
    local mineUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local saveKey = table.concat({mineUid,NCCIRCUS_NEW_LIBAO})
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
    local newMarkTime = 0
    for i,v in ipairs(libaoData) do
         -- 此处+1是为了兼容start为空的礼包
        local libaoTime = math.round(atoi(v['start']) / 1000) + 1
        if libaoTime > lastMarkTime then
            newMarkTime = libaoTime
        end
    end
    if newMarkTime > lastMarkTime  then
        if isSaveValue then
           cc.UserDefault:getInstance():setIntegerForKey(saveKey, newMarkTime)
        end
       return true
    end
    return false
end
function NCCircusCtl:checkTipIcon()
    if self:isOpen() and self:isHaveNewLibao() then
        self:tryCreateIcon()
    end
end

function NCCircusCtl:getIconConfig()
    return { iconName = "game.NightCity.dockCity.NCCircusTipIcon", iconType = 6, order = 2 }
 end
 function NCCircusCtl:tryCreateIcon()
     UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
 end
 
 function NCCircusCtl:tryDestroyIcon()
     UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
 end
function NCCircusCtl:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function NCCircusCtl:isOpen( ... )
    if isCrossServerNow() then return end
    local buildInfo = NCFunBuildController:getInstance():getBuildInfoByBuildingkey( FUN_NC_BUILD_MAIN_ID)
    if  not buildInfo then return end
    --主堡等级显示
    local level_limit = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","NCCircus_config", "level_limit")
    
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if level_limit~= "" and mainCityLv < tonumber(level_limit) then return end
    --if DynamicResourceController2:call("checkDynamicResource", "NCCircus_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("night_city_mall") == false then return end
    CCLoadSprite:call("loadDynamicResourceByName", "NCCircus_face")
    return true
end



function NCCircusCtl:showPopView()
    local view = Drequire("game.NightCity.dockCity.NCCircusView"):create()
    PopupViewController:addPopupInView(view)
end




function NCCircusCtl:purge()
    _Act57661Instance = nil
end

return NCCircusCtl

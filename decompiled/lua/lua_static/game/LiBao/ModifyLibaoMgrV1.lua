-- @Author: tangwen
-- @Desc:   礼包合并为group 管理类
-- @Note:   None
local ModifyLibaoMgrV1 = class("ModifyLibaoMgrV1")

local FreeDataKey = {
    k2 = "id",
    k3 = "name",
    k4 = "m_slogan",
    k5 = "popup_image",
    k6 = "ios_md5",
    k7 = "android_md5"
}

local _instance = nil
function ModifyLibaoMgrV1.getInstance()
    if _instance == nil then
        _instance = ModifyLibaoMgrV1.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ModifyLibaoMgrV1:ctor()

    self.m_readyBuyEvent = utils.getEventClass():new()
    -- if self:isOpen() then
    --     cclog("do registerScriptObserver true")
    --     registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
    -- end
    LiBaoController.getInstance():getLibaoReadyEvent():add(self.onLibaoReady,self)
    registerScriptObserver(self, self.updateItemNum, "GOLDEXCHANGE_REFRESH_COMMAND")
    self:tryListenTrigger()
end

function ModifyLibaoMgrV1:updateItemNum()
       self.m_tablMap = nil
end
function ModifyLibaoMgrV1:fireEventRef(key, dict)
    if key == "checkRes" then
        local tabList, _ = self:getTabShowTypeBySort()
        if table.isNilOrEmpty(tabList) == false then
            local goldList = tabList[1]
            if table.isNilOrEmpty(goldList) == false then
                table.sort(goldList, function(a, b) 
                    local newPopupA = LiBaoController.getInstance():getNewPopupValue(a)
                    local newPopupB = LiBaoController.getInstance():getNewPopupValue(b)
                    if newPopupA == newPopupB then
                        return atoi(a.id) > atoi(b.id)
                    end
                    return newPopupA > newPopupB
                end)
        
                for i,v in ipairs(goldList or {}) do
                    if string.isNilOrEmpty(v.popup_image) == false and string.isNilOrEmpty(v.md5) == false then
                        if LiBaoController:getInstance():call("checkGiftFilesOk", v.popup_image, v.md5, v.type) == false then
                            LuaController:call("luaUpdateNewResource", v.popup_image, v.md5, 3)
                        end
                    end
                    if i >= 10 then
                        break
                    end
                end
            end
        end
    end
end

function ModifyLibaoMgrV1:tryListenPayBack(  )
    if not self.m_hadListenPayBack and self:isOpen() then
        self.m_hadListenPayBack = true
        local scene = cc.Director:sharedDirector():getRunningScene()
        registerScriptObserver(scene, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
        registerScriptObserver(scene, self.onExchangeChangeEnd, "GoldExchange.Change.end")
    end
end


local FreeLibaoCmd = class("FreeLibaoCmd", LuaCommandBase)
function FreeLibaoCmd.create()
    local ret = FreeLibaoCmd.new()
    ret:initWithName("dailyfreeexchange.data")
    return ret
end

function FreeLibaoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- utils.dump(tbl,"FreeLibaoCmd:handleReceive~~~~")
    ModifyLibaoMgrV1.getInstance():handleFreeLibao(tbl)

    return true
end

local UseFreeLibaoCmd = class("UseFreeLibaoCmd", LuaCommandBase)
function UseFreeLibaoCmd.create()
    local ret = UseFreeLibaoCmd.new()
    ret:initWithName("dailyfreeexchange.reward")
    return ret
end

function UseFreeLibaoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- utils.dump(tbl,"UseFreeLibaoCmd:handleReceive~~~~")

    createTableFlyReward(tbl.rewardArray)
    ModifyLibaoMgrV1.getInstance().m_curFreeLibao = '0'
    CCSafeNotificationCenter:postNotification("GoldExchange.Get.FreeLibao")
    return true
end

function ModifyLibaoMgrV1:handleFreeLibao( tbl )
    self.m_curFreeLibao = tbl

    if not string.isNilOrEmpty(tbl.daily_free_exchange and tbl.daily_free_exchange.k1) then
        local _ = self:getRewardRequester() and self:getRewardRequester().startReqIds and self:getRewardRequester():startReqIds({tbl.daily_free_exchange.k1})
    end
end

function ModifyLibaoMgrV1:getRewardRequester(  )
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function ModifyLibaoMgrV1:onGetRewardDetailBack( data,fromType )
    self.m_freeLibaoReward = data and data[1] and data[1].data
end

function ModifyLibaoMgrV1:getReadyBuyEvent(  )
    return self.m_readyBuyEvent
end

function ModifyLibaoMgrV1:isOpen(  )
    if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("new_packagepage")
    return self.m_openFlag
end


function ModifyLibaoMgrV1:purge()
    -- if self:isOpen() then
    --     unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    -- end

    -- if self.m_hadListen then
    --     self.m_hadListen = nil
    --     local ev = TriggerEventUtils.getTriggerEvent()
    --     if ev then
    --         ev:remove(self.onEventTrigger,self)
    --     end
    -- end
    
    self.m_openFlag = nil
    self.m_openFlagFreeLibao = nil
    self.m_curFreeLibao = nil
    self.m_hadListenPayBack = nil
    self.m_rewardRequester = nil
    self.m_tablMap = nil
    self.m_priceGroupMap = nil
    unregisterScriptObserver(self, "GOLDEXCHANGE_REFRESH_COMMAND")
end

function ModifyLibaoMgrV1:getLibaoViewPath(  )
    return self:isOpen() and "game.LiBao.LibaoCommonView_V1" or "game.LiBao.LibaoCommonView"
end

function ModifyLibaoMgrV1:tryUpdateGroup(  )
    
end

function ModifyLibaoMgrV1:getAllSameGroup(  )
    local tablMap = self.m_tablMap
    local priceGroupMap = self.m_priceGroupMap
    if not tablMap  then
        tablMap = {}
        priceGroupMap = {}
        local nowTab = LiBaoController.getInstance():getTabShowTypeBySort()
        for tabIdx,tab_v in pairs(nowTab) do
            for _, itemData in ipairs(tab_v) do
                local price_group = itemData.priceGroup
                local p10 = itemData.para10
                local p4 = itemData.para4
                p10 = not string.isNilOrEmpty(p10) and p10 or (not string.isNilOrEmpty(p4) and p4) or "1"
                if not string.isNilOrEmpty(price_group) and not string.isNilOrEmpty(p10) then
                    priceGroupMap[price_group] = priceGroupMap[price_group] or {}
                    local p10_arr = string.split(p10,',')
                    table.sort(p10_arr,function ( f,s )
                        return (tonumber(f) or 0) > (tonumber(s) or 0)
                    end)

                    for i,v in ipairs(p10_arr) do
                        local p10_key = p10_arr[i]
                        if not string.isNilOrEmpty(p10_key) then
                            p10_key = tonumber(p10_key)
            
                            if not table.isNilOrEmpty(nowTab[p10_key]) then
                                tablMap[itemData.id] = p10_key
                                if not table.contains(priceGroupMap[price_group],itemData) then
                                    table.insert(priceGroupMap[price_group],itemData)
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
        self.m_tablMap = tablMap
        self.m_priceGroupMap = priceGroupMap
    end
    return tablMap
end

function ModifyLibaoMgrV1:_findTabIdx( itemData )
    local tabIdx = self:getAllSameGroup()[itemData.id]
    if tabIdx then
        return tabIdx
    end

    local p4 = itemData.para4
    if not string.isNilOrEmpty(p4) then
        return tonumber(p4 or '1') or 1
    end
    return 1
end

--根据
function ModifyLibaoMgrV1:getSameGroupDataByPriceGroup(priceGroup,nowTab)
    
    local libao_inst = LiBaoController.getInstance()

     if not nowTab then
        self:getAllSameGroup()
        nowTab = self.m_priceGroupMap[priceGroup]
    end
     if not table.isNilOrEmpty(nowTab) then
        local price_group = priceGroup
        local res = {}
        for _,v in ipairs(nowTab) do
            if v.priceGroup == price_group then
                local cur,max = self:getLiBaoBuyTimes(v),
                    LiBaoController.getInstance():getLiBaoMaxCount(v)
                if cur < max or max < 0 then
                    table.insert(res,v)
                end
            end
        end
         
        table.sort(res,function ( f,s )
            return tonumber(f.dollar) < tonumber(s.dollar)
         end)
       -- self:applySortRule(res)
        return res
    end
    return nil
end 
function ModifyLibaoMgrV1:getSameGroupData( itemData,nowTab )
    if not itemData or string.isNilOrEmpty(itemData.priceGroup) then
        return nil
    end

    local libao_inst = LiBaoController.getInstance()
    if not nowTab then
        self:getAllSameGroup()
        nowTab = self.m_priceGroupMap[itemData.priceGroup]
        -- local tabidx = self:_findTabIdx(itemData)
        -- nowTab = LiBaoController.getInstance():getTabShowTypeBySort()
        -- nowTab = nowTab and nowTab[tabidx or 1]
    end

    if not table.isNilOrEmpty(nowTab) then
        local price_group = itemData.priceGroup
        local res = {}
        for _,v in ipairs(nowTab) do
            if v.priceGroup == price_group then
                local cur,max = self:getLiBaoBuyTimes(v),
                    LiBaoController.getInstance():getLiBaoMaxCount(v)
                if cur < max or max < 0 then
                    table.insert(res,v)
                end
            end
        end

        self:applySortRule(res)
        return res
    end
    return nil
end

function ModifyLibaoMgrV1:applySortRule( arr )
    self:chooseFirstShow(nil,arr)
end

-- 1:dataArr第条数据有 subPop 按supPop从大到小排序
-- 2: 不满足1 时按 价格从小到大显示
function ModifyLibaoMgrV1:chooseFirstShow( priceGroup,dataArr )
    -- to do now is use max price as first libao
    local condition_1 = #table.findAll(dataArr,function ( cur )
        return not not cur.subPop
    end) == #dataArr

    if condition_1 then
        table.sort(dataArr,function ( f,s )
            return tonumber(f.subPop) > tonumber(s.subPop)
        end)

        return dataArr[1]
    end

    table.sort(dataArr,function ( f,s )
        return tonumber(f.dollar) < tonumber(s.dollar)
    end)

    return dataArr[1]
end

function ModifyLibaoMgrV1:_mergeGroupData( tArr )
    local res = {}
    -- 找出所有组
    local groupData = {}
    for _,v in ipairs(tArr) do
        if v.priceGroup then
            groupData[v.priceGroup] = groupData[v.priceGroup] or {}
            table.insert(groupData[v.priceGroup],v)
        end
    end

    local price_groups = table.keys(groupData)

    -- 选出组内第一个显示
    local firstShow = {}
    for k,v in pairs(groupData) do
        firstShow[k] = self:chooseFirstShow(k,v).id
    end

    
    -- 消除组内其它成员,只保留组内第一个显示的
    for _,v in ipairs(tArr) do
        if not v.priceGroup or (table.contains(price_groups,v.priceGroup) and firstShow[v.priceGroup] == v.id) then
            local cur,max = self:getLiBaoBuyTimes(v),
                    LiBaoController.getInstance():getLiBaoMaxCount(v)
            if cur < max or max < 0 then
                table.insert(res,v)
            end
        end
    end

    -- check
    local checkId = {}
    for _,v in ipairs(res) do
        if v.priceGroup then
            table.insert(checkId,v.priceGroup)
        end
    end

    return res
end

function ModifyLibaoMgrV1:getTabShowTypeBySort(  )
    local r = LiBaoController.getInstance():getTabShowTypeBySort()
    if self:isOpen() and not table.isNilOrEmpty(r) and not table.isNilOrEmpty(r[1]) then
        local res = {}


        for i,v in pairs(r) do
            res[i] = self:_mergeGroupData(r[i])

            -- 添加免费礼包
            if i == 1 and self:isFreeLibaoOpen() then
                local fl = self:getFreeLibao()
                if fl then
                    local randomIndex = self:getFreeLibaoRandomPos(#res[1])
                    randomIndex = 1
                    table.insert(res[1],randomIndex,self:getFreeLibao())
                end
            end
        end
        return res
    end

    return r
end

function ModifyLibaoMgrV1:getTodayFlagKey(  )
    return "FreeLibao_RPos"
end

function ModifyLibaoMgrV1:_getAndSaveRdx( timeNow,curMaxLibaoNum )
    local f1 = math.random(1,curMaxLibaoNum)
    local t = {f1,utils.trimTimeStampToZero(timeNow) + 86400}
    utils.accessLocal(self:getTodayFlagKey(),table.concat(t,";"))
    return f1
end

function ModifyLibaoMgrV1:getFreeLibaoRandomPos( curMaxLibaoNum )
    curMaxLibaoNum = curMaxLibaoNum or 1
    local saveTime = utils.accessLocal(self:getTodayFlagKey(),nil,"")

    local timeNow = utils.timeNow()

    if not string.isNilOrEmpty(saveTime) then
        local timeArr = string.split(saveTime,";")
        local f1 = tonumber(timeArr[1])
        local f2 = tonumber(timeArr[2])

        
        if f1 and f2 and timeNow < f2 then
            return math.min(f1,curMaxLibaoNum)
        end
    end

    return self:_getAndSaveRdx(timeNow,curMaxLibaoNum)
end

function ModifyLibaoMgrV1:getCurLiBaoMapInLua( show_type, beFilled )
    local r = LiBaoController.getInstance():getCurLiBaoMapInLua(show_type)
    if table.isNilOrEmpty(r) then
        local all_libao = LiBaoController.getInstance():getGoldExchangeList()
        r = table.findAll(all_libao or {},function ( cur )
            return cur.show_type == show_type
        end)
    end
    if self:isOpen() and not table.isNilOrEmpty(r) then
        local res = self:_mergeGroupData(r)
        return res,r
    end

    return r
end

function ModifyLibaoMgrV1:getLibaoByShowType( show_type )
    local all_libao = LiBaoController.getInstance():getGoldExchangeList()
    return table.findAll(all_libao or {},function ( cur )
        return cur.show_type == show_type
    end)
end

function ModifyLibaoMgrV1:getGoldItemListFunc(  )
    return self:isOpen() and LibaoCommonFunc.getGoldItemList_modifyLibaoV1 or LibaoCommonFunc.getGoldItemList
end

function ModifyLibaoMgrV1:setReadyToBuy( exchangeId,itemData )
    self.m_readyBuyArr = self.m_readyBuyArr or {}
    table.insert(self.m_readyBuyArr,exchangeId)

    self:recLastBuyLiabo(itemData)

    self.m_readyBuyEvent:emit(exchangeId,itemData)
end

function ModifyLibaoMgrV1:tellLibaoInGroupIndex( itemData )
    local sg = self:getSameGroupData(itemData)
    if sg then
        local exchangeId = itemData.id
        local _,idx = table.find(sg,function ( cur )
            return cur.id == exchangeId
        end)

        return idx
    end
end

function ModifyLibaoMgrV1:tellIsSameGroup( libao1,libao2 )
    if table.isNilOrEmpty(libao1) or table.isNilOrEmpty(libao2) then
        return false
    end

    if string.isNilOrEmpty(libao1.priceGroup) or string.isNilOrEmpty(libao2.priceGroup) then
        return false
    end

    return libao1.priceGroup == libao2.priceGroup
end

--[[
    注:此方法是获取or修改当前礼包可购次数的接口
]]
function ModifyLibaoMgrV1:getLiBaoBuyTimes(itemData)
    if not itemData or not itemData.id then
        return 0
    end

    local exchangeId = itemData.id
    self:accessNowBuyTimes()

    if not self.m_nowBuyTimes[exchangeId] and
        not string.isNilOrEmpty(itemData.nowBuyTimes) and tonumber(itemData.nowBuyTimes) then
        self.m_nowBuyTimes[exchangeId] = tonumber(itemData.nowBuyTimes)
    end

    return math.min(self.m_nowBuyTimes[exchangeId] or 0,LiBaoController.getInstance():getLiBaoMaxCount(itemData))
end

function ModifyLibaoMgrV1:getLiBaoBuyTimesById( exchangeId )
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    return self:getLiBaoBuyTimes(itemData)
end

function ModifyLibaoMgrV1:accessNowBuyTimes(  )
    self.m_nowBuyTimes = self.m_nowBuyTimes or {}
    return self.m_nowBuyTimes
end

function ModifyLibaoMgrV1:setLiBaoBuyTimes( exchangeId,val )
    if exchangeId and val then
        self:accessNowBuyTimes()
        self.m_nowBuyTimes[exchangeId] = (self.m_nowBuyTimes[exchangeId] or 0) + val
        local itemData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
        if not table.isNilOrEmpty( itemData ) then
            itemData.nowBuyTimes = self.m_nowBuyTimes[exchangeId]
        end
    end
end

function ModifyLibaoMgrV1:getAfterPayExchangeId(  )
    local afterPayEidEvent = self.m_afterPayEidEvent
    if not afterPayEidEvent then
        afterPayEidEvent = utils.getEventClass(  ):create()
        self.m_afterPayEidEvent = afterPayEidEvent
    end
    return afterPayEidEvent
end

function ModifyLibaoMgrV1.onPaymentBack( sceneIns,libaoId_ccstring )
    local self = _instance
    local need_refresh_flag = false
    local hadBuyDiamondLibao = false
    if not table.isNilOrEmpty(self.m_readyBuyArr) then
        for i=#self.m_readyBuyArr,1,-1 do
            local exchangeId = self.m_readyBuyArr[i]
            if LiBaoController.getInstance():tellIsDiamondLibao(exchangeId) then
                hadBuyDiamondLibao = true
            end
            self:setLiBaoBuyTimes(exchangeId,1)
            self:getAfterPayExchangeId():emit(exchangeId)
            need_refresh_flag = true
            table.remove(self.m_readyBuyArr,i)
        end
    end

    -- if need_refresh_flag then

        self:tryCleanEntry()
        self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
            self:tryCleanEntry()
            if self.m_exchangeChangeEnd or hadBuyDiamondLibao then
                self.m_exchangeChangeEnd = false
                CCSafeNotificationCenter:postNotification("GoldExchange.Change.end.v1")
            end
            -- CCSafeNotificationCenter:postNotification(GOLDEXCHANGE_GROUP_LIST_CHANGE)
        end, 0.5, false)

        -- "GoldExchange.Change.end"
        -- CCSafeNotificationCenter:postNotification("GoldExchange.Change.end")
        -- CCSafeNotificationCenter:postNotification(GOLDEXCHANGE_GROUP_LIST_CHANGE)
    -- end
end

function ModifyLibaoMgrV1:onExchangeChangeEnd()
    self.m_exchangeChangeEnd = true
end

function ModifyLibaoMgrV1:tryCleanEntry()
    if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

function ModifyLibaoMgrV1:getFreeLibao(  )
    if not table.isNilOrEmpty(self.m_freeLibaoReward) and
        (self.m_curFreeLibao and self.m_curFreeLibao.canReward == '1') then
        local free_temp = self.m_freeTemp
        if not free_temp then
            free_temp = utils.jsonDecode([[
                {"popup_image":"LiBao_zhaiyue_default","m_bestSeller":0,"price":"9999.99","bought":false,"m_speedGiftType":-1,"m_info":"","qq":"648","para5":"","oldprice":"9999.99","kg":"1000","show_type":"","buyMore":false,"para2":"","dollar":"99.99","group_type":"","m_sellCount":0,"para1":"","popup":"900","name":"600000","md5":"d9cd9e411e7b8ea55aaa11e038a23009","percent":"10000","refresh":"","rate":"","dmm":"11800","group_rate":0,"couponItem":"","count":0,"time":0,"gift_show":"","m_sortorder":0,"vk":"1040","item":"200335;100|200305;100|200325;100|200315;100|200208;200|200206;200|200216;200|200202;100|211508;140000|210090;120000|209861;100000|213782;1000|214122;60|212069;100000","end":1567123199,"buyLimit":"1","only_once":"1","subPop":"500","type":"3","para4":"1","id":"20190829","product_id":"gold_5","exDataMap":["900"],"para3":"6","equipment":"","group":0,"nowBuyTimes":"0","isPayCallBack":false,"start":"1567008000000","gold_doller":"0","m_slogan":"600000","m_stamp":"","m_freeFlag":true}
            ]])
            self.m_freeTemp = free_temp
        end

        local res = clone(free_temp)

        -- 组合数据
        local t = {}
        for i,v in ipairs(self.m_freeLibaoReward) do
            table.insert(t,v.value.id .. ";" .. v.value.num)
        end
        res.item = table.concat(t,"|")

        for k,v in pairs(self.m_curFreeLibao.daily_free_exchange) do
            local libaok = FreeDataKey[k]
            if libaok then
                res[libaok] = v
            end
        end

        return res
    end
end

function ModifyLibaoMgrV1:isFreeLibaoOpen(  )
    if self.m_openFlagFreeLibao then
        return self.m_openFlagFreeLibao
    end

    self.m_openFlagFreeLibao = CCCommonUtilsForLua:isFunOpenByKey("daily_free_exchange")
    return self.m_openFlagFreeLibao and self:isOpen()
end

function ModifyLibaoMgrV1:tryListenTrigger(  )
    if not self.m_hadListen then
        self.m_hadListen = true
        TriggerEventUtils.getTriggerEvent():add(self.onEventTrigger,self)
    end
end

function ModifyLibaoMgrV1:onEventTrigger( event_type )
    -- 参考 TriggerActivityCmd 类型定义
    -- 59 登录游戏初始化结束
    if event_type == 59 then
        self:tryRequestFreeLibao()
    end
end

function ModifyLibaoMgrV1:tryRequestFreeLibao(  )
    if self:isFreeLibaoOpen() then
        FreeLibaoCmd.create():send()
    end
end

function ModifyLibaoMgrV1:requestUseFreeLibao(  )
    if self:isFreeLibaoOpen() then
        UseFreeLibaoCmd.create():send()
    end
end

function ModifyLibaoMgrV1:recLastBuyLiabo( itemData )
    if itemData then
        self.m_lastBuyLibao = itemData
    end
    return self.m_lastBuyLibao
end

function ModifyLibaoMgrV1:resetPriceGroupIdx(  )
    self.m_lastBuyLibao = nil
end

--start from 1
function ModifyLibaoMgrV1:recPayPageIndex( pageIndex )
    if pageIndex then
        self.m_curBuyPageIndex = pageIndex
    end
    return  self.m_curBuyPageIndex
end

function ModifyLibaoMgrV1:resetPayPageIndex(  )
    self.m_curBuyPageIndex = nil
end

function ModifyLibaoMgrV1:accessGuideOpenPriceGroup( var )
    if var == nil then
        return utils.accessLocal( 'check_pg', nil, '0' ) == '0'
    else
        utils.accessLocal( 'check_pg', var and '0' or '1' )
    end
end

function ModifyLibaoMgrV1:accessGuideCharacterFlag( var )
    if var == nil then
        return self.m_hadSetCharacter
    else
        self.m_hadSetCharacter = var
    end
end

function ModifyLibaoMgrV1:getEmitPriceGrouEvent(  )
    local priceGroupEv = self.m_priceGroupEv
    if not priceGroupEv then
        priceGroupEv = utils.getEventClass(  ):create()
        self.m_priceGroupEv = priceGroupEv
    end
    return priceGroupEv
end

function ModifyLibaoMgrV1:getLibaoDiamondBuyEvent(  )
    local diamondBuyEv = self.m_diamondBuyEv
    if not diamondBuyEv then
        diamondBuyEv = utils.getEventClass(  ):create()
        self.m_diamondBuyEv = diamondBuyEv
    end
    return diamondBuyEv
end

function ModifyLibaoMgrV1:emitPriceGroupEvent(  )
    if self.m_hadEmitPriceGroupEvent then
        return
    end
    self.m_hadEmitPriceGroupEvent = true

    if self:accessGuideOpenPriceGroup() then
        self:accessGuideOpenPriceGroup(false)

        self:getEmitPriceGrouEvent():emit()
        self:getEmitPriceGrouEvent():removeAll()
    end
end


function ModifyLibaoMgrV1:onLibaoReady(  )
    self.m_tablMap = nil
    self:getAllSameGroup()
end

return ModifyLibaoMgrV1
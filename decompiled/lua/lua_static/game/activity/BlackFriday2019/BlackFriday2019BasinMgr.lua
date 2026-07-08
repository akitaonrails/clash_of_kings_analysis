local superClass = require("game.activity.GoldBasin.GoldBasinController")
local BlackFriday2019BasinMgr = class("BlackFriday2019BasinMgr",superClass)
--[[
]]

local RefreshSelfKeys = {
    "free",
    "rewards",
    "score",
    "total_gold"
}

local _instance = nil
function BlackFriday2019BasinMgr.getInstance()
    if _instance == nil then
        _instance = BlackFriday2019BasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BlackFriday2019BasinMgr:requestBowlInfo(  )
    utils.requestServer("discount.data",nil,nil,function ( tbl )
        -- utils.dump(tbl,"BlackFriday2019BasinMgr:requestBowlInfo data")
        
        self.m_curData = tbl

        if self.postRedCount then
            self:postRedCount()
        end
    end)
end

function BlackFriday2019BasinMgr:mergeItemAndSkill( tbl )
    if not table.isNilOrEmpty( tbl.skillArray) then
        for _,v in ipairs(tbl.skillArray) do
            local t = {}
            for k1,v1 in pairs(v) do
                t[k1] = v1
            end
            t.itemId = v.skillId
            t.addCount = v.num
            table.insert(tbl.itemArray,t)
        end
    end
end

function BlackFriday2019BasinMgr:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    utils.requestServer("discount.lottery",
        {{"num",CCInteger:create(prayTimes)},{"useFree",CCBool:create(isFree)}},nil,function ( tbl )
        tbl.m_prayFrom = from

        self:mergeItemAndSkill(tbl)
        self:refreshData(tbl)
        self.m_onBowlPrayEvent:emit(tbl)

        ---- utils.dump(tbl,"BlackFriday2019BasinMgr:requestBowlPray data")

        if self.postRedCount then
            self:postRedCount()
        end
    end)
end

function BlackFriday2019BasinMgr:requestNafuRecord(  )
    utils.requestServer("treasurebowl.lotteryrecord",nil,nil,function ( tbl )
        if tbl.recordArray then
            table.sort(tbl.recordArray,function ( f,s )
                return tonumber(f.time) > tonumber(s.time)
            end)
        end

        self.m_onNafuRecordEvent:emit(tbl)
        ---- utils.dump(tbl,"BlackFriday2019BasinMgr:requestNafuRecord data")
    end)
end

function BlackFriday2019BasinMgr:reqLuckDrawByAd( adType )
    if adType == AD_TYPE.FESTIVAL_DRAW then
        utils.requestServer("discount.lottery",
            {{"num",CCInteger:create(1)},{"useFree",CCBool:create(true)},{"videoType",CCInteger:create(adType)}},nil,function ( tbl )
            tbl.m_prayFrom = "nafu"

            self:mergeItemAndSkill(tbl)
            self:refreshData(tbl)
            self.m_onBowlPrayEvent:emit(tbl)
            -- utils.dump(tbl,"BlackFriday2019BasinMgr:reqLuckDrawByAd data")
            require("game.controller.LuaAdController").getInstance():setData(tbl)
        end)
    end
end

local BoxRewardCmd = class("BoxRewardCmd", LuaCommandBase)
function BoxRewardCmd.create(boxIndex,mgrIns)
    local ret = BoxRewardCmd.new()
    ret:initWithName("discount.acceptboxreward")
    ret:putParam("boxIndex",CCInteger:create(boxIndex))
    ret.__mgrIns = mgrIns
    return ret
end

function BoxRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if tbl.infoDic and tbl.infoDic.boxIndex then
        local tIns = self.__mgrIns or BlackFriday2019BasinMgr.getInstance()
        tIns.m_curData = tIns.m_curData or {}
        if string.isNilOrEmpty(tIns.m_curData.processBoxStr) then
            tIns.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
        else
            tIns.m_curData.processBoxStr = string.format("%s;%s",tIns.m_curData.processBoxStr,tbl.infoDic.boxIndex)
        end
    end
    createTableFlyReward(tbl.rewardArray)
    return true
end

function BlackFriday2019BasinMgr:tryPray( coinNum,prayNum,costCoin,from,notRepeatReq )
    if coinNum == 0 then
        self:requestBowlPray(prayNum,not costCoin,from)
        return true
    else
        local _,mygold = utils.getItemNameByItemId(self:getTicketId())
        mygold = mygold and mygold:call("getCNT") or 0
        if mygold >= coinNum  then
            self:requestBowlPray(prayNum,false,from)
            return true
        elseif notRepeatReq then
            LuaController:flyHint("", "", getLang("168037"))
        else
            if self.m_isCheckFlag and self.m_lotteryId then
                local ShopMallController = require("game.shop.ShopMallController")
                -- 注意此处的表是使用 . 语法 的第一个参数
                ShopMallController.buyShopItem({retGetShopItemInfo=function ( data )
                    -- utils.dump( data, "after buyShopItem,,,," )
                    self:tryPray(coinNum,prayNum,costCoin,from,true)
                    end,m_mallId=ShopMallController.getTicketMallId()},self.m_lotteryId,coinNum)
            else
                local ShopMallController = require("game.shop.ShopMallController")
                ShopMallController.showBuyTicketView(ShopMallController.getTicketType().BlackFriday2019Basin)
            end
        end
    end
    return false
end

function BlackFriday2019BasinMgr:getItemInBasin(  )
    local t = self.m_itemInBasin
    if not t then
        t = CCCommonUtilsForLua:getGroupByKey(self:getLocalXmlGroupName()) or {}
        self.m_itemInBasin = t
    end
    local t_data = self.m_curData.goodsArray
    for _,v in ipairs(t_data) do
        local ld_info = table.find(t, function (cur)
            return cur.goods_id == v.goodsId and cur.goods_num == v.goodsNum
        end)
        if ld_info then
            for k1,v1 in pairs(ld_info) do
                v[k1] = v1
            end
        end
    end
    return t_data
end

function BlackFriday2019BasinMgr:getLocalXmlGroupName(  )
    return "discount_gamble"
end

function BlackFriday2019BasinMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        BoxRewardCmd.create(boxInfo._boxIndex__,self):send()
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

function BlackFriday2019BasinMgr:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res,self)
    view.ui.m_titleTxt:setString(getLang("137452"))
    PopupViewController:addPopupView(view)
end

function BlackFriday2019BasinMgr:showRateHelp( res )
    assert(self.m_curData,"no self.m_curData")
    local view = Drequire("game.activity.GoldBasin.BasinRateView"):create(self.m_curData)
    PopupViewController:addPopupView(view)
end

function BlackFriday2019BasinMgr:showGoldBasinRewardPreview( data )
    local view = Drequire("game.activity.GoldBasin.GoldBasinRewardPreview"):create(data,self)
    PopupViewController:addPopupInView(view)
end

function BlackFriday2019BasinMgr:isEnableNpc(  )
    return false
end

function BlackFriday2019BasinMgr:isOpen(  )
    return require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():isOpen()
end

function BlackFriday2019BasinMgr:getLotteryType(  )
    return require("game.shop.ShopMallController").getTicketType().BlackFriday2019Basin
end

return BlackFriday2019BasinMgr
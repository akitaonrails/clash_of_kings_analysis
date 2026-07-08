-- @Author: tangwen
-- @Date:   2019-07-04 16:09:00
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-23 14:31:07

local superClass = require("game.controller.KpiActMgr")

local MagicDrawCardMgr = class("MagicDrawCardMgr",superClass)

local _instance = nil
function MagicDrawCardMgr.getInstance()
    if _instance == nil then
        _instance = MagicDrawCardMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function MagicDrawCardMgr:ctor()
    superClass.ctor(self,"57459","MagicDrawCard_face","magic_skill_draw")
    self.m_playEvent = utils.getEventClass():new()
end

function MagicDrawCardMgr:getRedDotMgrIns(  )
    local mgrIns = self.m_redDotMgrIns
    if not mgrIns then
        mgrIns = require("game.RedDotMgr.RedDotMgr"):create("magicdraw")
        self.m_redDotMgrIns = mgrIns
    end

    return mgrIns
end

function MagicDrawCardMgr:purge()
    superClass.purge(self)
	self.m_curData = nil
end

function MagicDrawCardMgr:getPlayEvent(  )
	return self.m_playEvent
end

--[[
]]

function MagicDrawCardMgr:requestInfo(  )
    utils.requestServer("magicgamble.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:showView(self.m_curData)
    end)
end

function MagicDrawCardMgr:requestPlay( prayTimes,isFree,from, adType )
    utils.requestServer("magicgamble.lottery",
    {   {"num",CCInteger:create(prayTimes)},
        {"useFree",CCBool:create(isFree)},
        adType and {"videoType",CCInteger:create(adType)}
    },nil,function ( tbl )
        tbl.m_from = from
        if adType then
			require("game.controller.LuaAdController").getInstance():setData(tbl)
        end
        self.m_curData.nextFreeTime = tbl.nextFreeTime
        for _,v in ipairs(tbl.itemArray) do
            v.type = '7'

            v.value = {}
            v.value.itemId = v.itemId
            v.value.rewardAdd = v.addCount

            v.value.uuid = v.uuid
            v.value.useDate = v.useDate
            v.value.vanishTime = v.vanishTime
            v.value.para1 = v.para1
        end
        -- createTableFlyReward(tbl.itemArray)

        local tbl = tbl.itemArray
        if table.isNilOrEmpty( tbl ) then
            return
        end

        local rwdArr = luaToArray(tbl)    
        PortActController:call("flyReward", rwdArr, true)
        
        local r = {}
        for _,v in ipairs(tbl) do
            table.insert(r,string.join( ' ', utils.getItemNameByItemId( v.itemId ),'+',v.addCount ))
        end
        CCCommonUtilsForLua:call("flyHint", "", "", table.concat(r,'  '))
        
        self.m_playEvent:emit(self.m_curData,tbl.itemArray)
    end)
end

function MagicDrawCardMgr:getUIResName(  )
    return self.m_dynRes
end

function MagicDrawCardMgr:getSpineResName(  )
    return "MagicDrawCard2_face"
end

function MagicDrawCardMgr:showView( data )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        local skinname = self:getSpineResName()
        if utils.isSpineResReady(skinname) and CCLoadSprite:call("loadDynamicResourceByName", self:getUIResName()) then
    		view = Drequire("game.activity.MagicDrawCard.MagicDrawCardView"):create(data or self.m_curData)
        	PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function MagicDrawCardMgr:isResReady(  )
    return not not CCLoadSprite:call("loadDynamicResourceByName", self:getUIResName())
end

function MagicDrawCardMgr:isSpineResReady( skinname )
    return utils.isSpineResReady(skinname)
end

function MagicDrawCardMgr:tryPlay( coinNum,prayNum,costCoin,from )
    if coinNum == 0 then
        self:requestPlay(prayNum,not costCoin,from)
        return true
    else
        local _,mygold = utils.getItemNameByItemId(self:getTicketId())
        mygold = mygold and mygold:call("getCNT") or 0
        if mygold >= coinNum  then
            self:requestPlay(prayNum,false,from)
            return true
        else
            local ShopMallController = require("game.shop.ShopMallController")
            if self.m_isCheckFlag and self.m_lotteryId then
                -- 注意此处的表是使用 . 语法 的第一个参数
                ShopMallController.buyShopItem({retGetShopItemInfo=function (  )
                    self:tryPlay(coinNum,prayNum,costCoin,from)
                    end,m_mallId=ShopMallController.getTicketMallId()},self.m_lotteryId,coinNum)
            else
                ShopMallController.showBuyTicketView(ShopMallController.getTicketType().MagicDrawCard)
            end
        end
    end
    return false
end

function MagicDrawCardMgr:getTicketId(  )
    return self.m_curData and self.m_curData.gambleData and tonumber(self.m_curData.gambleData.currId) or 213919
end

function MagicDrawCardMgr:getCurrentData(  )
    return self.m_curData
end

function MagicDrawCardMgr:getData(  )
    return self.m_curData
end

function MagicDrawCardMgr:accessLotteryId( id )
    if id then
        self.m_lotteryId = id
    else
        return self.m_lotteryId
    end
end

function MagicDrawCardMgr:setCheckFlag( flag )
    self.m_isCheckFlag = flag
end

function MagicDrawCardMgr:getItemInRope(  )
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("magic_gamble_goods")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.goods_id] = v
        end
        self.m_itemInBasin = t
    end

    local t_data = self.m_curData.goodsArray
    local res = {}
    for _,v in ipairs(t_data) do
        local ld_info = t[v.goodsId]
        if ld_info and ld_info.show == '1' then
            for k1,v1 in pairs(ld_info) do
                v[k1] = v1
            end
            table.insert(res,v)
        end
    end

    return res
end

function MagicDrawCardMgr:getEntryIcon(  )
    if self:isOpen() and self:isResReady() then
        local timeOpen,leftTime = ActivityController.getInstance():isActivityOpenWithTime(self.m_actId)
        if timeOpen and leftTime > 0 then
            return Drequire("game.activity.MagicDrawCard.MagicDrawCardIcon"):create(leftTime)
        end
    end
end

function MagicDrawCardMgr:hasFreeReward( data )
    return data and not string.isNilOrEmpty(data.nextFreeTime) and utils.timeNow() > tonumber(data.nextFreeTime) / 1000
end

function MagicDrawCardMgr:getRedDotCount(  )
    if not self.m_curData then
        utils.requestServer("magicgamble.data",nil,nil,function ( tbl )
            if self:hasFreeReward(tbl) then
                self:getRedDotMgrIns():addDot(self:getActId())
            end
        end)
        return 0
    else
        local tn = self:hasFreeReward(self.m_curData) and 1 or 0
        if tn > 0 then
            self:getRedDotMgrIns():addDot(self:getActId())
        end
        return tn
    end
end

return MagicDrawCardMgr
--[[ 
    英雄招募：控制类
	2021.5.11	Awen
 ]]

local HeroRecruitController = class("HeroRecruitController")
local instance = instance or nil

------------------------------------------------- 
function HeroRecruitController:getInstance()
    if not instance then 
        instance = HeroRecruitController.new() 
    end
    return instance
end

-- 接收CPP调用
function HeroRecruitController:fireEventRef(newKey, dict)
    if newKey == "getTipConfig" then
        local actIcon, actRP = self:getTipConfig()
        if string.isNilOrEmpty(actIcon) == false then
            if CCLoadSprite:call("getSF", actIcon) then
                dict:setObject(CCString:create(actIcon), "actIcon")
            end
        end
        if actRP > 0 then
            dict:setObject(CCString:create("1"), "heroLuck")
        end
    elseif newKey == "openMainView" then
        self:openMainView()
    end
end

-- 打开主界面
function HeroRecruitController:openMainView()
    local view = Drequire('game.hero.recruit.HeroRecruitView').create()
    PopupViewController:addPopupInView(view)
end

-- 展示招募得到英雄
function HeroRecruitController:openResultView(data)
    local view = Drequire('game.hero.recruit.HeroRecruitResultView').create({heros = data.generallist})
    PopupViewController:addPopupView(view)
end

--[[ 查看奖池信息
    drawNew.info
    参数:
        无
    返回:
        pools|array|奖池数组
            drawId|string|奖池配置id
            drawItem|string|抽奖道具ID
            start|long|开始时间戳
            end|long|结束时间戳
            count|int|今天已经抽奖次数
            curFree|int|当前剩余免费次数
            totalFree|int|总免费次数
            wishHeroId|string|drawItem同级增加字段 ，<0表示没有设置
            wishPool|string|许愿池奖励，需要自己拆分字符串
 ]]
function HeroRecruitController:reqInfo()
    self.DrawList = nil
    utils.requestServer( "drawNew.info", nil, nil, function ( tbl )
		self.DrawList = tbl.pools
        for _,v in ipairs(self.DrawList or {}) do
            v.order = CCCommonUtilsForLua:call("getPropByIdGroup","general_draw_new_main",v.drawId,"order")
            v.keyHero = CCCommonUtilsForLua:call("getPropByIdGroup","general_draw_new_main",v.drawId,"keyHero")
        end
        table.sort(self.DrawList, function(a, b)
            return atoi(a.order) > atoi(b.order)
        end)
        CCSafeNotificationCenter:postNotification("HeroRecruitView:refreshView")
	end )
end

-- 获得配置
function HeroRecruitController:getConfig(drawId)
    for _,v in ipairs(self.DrawList or {}) do
        if v.drawId == drawId then
            return v
        end
    end
end

-- 获得免费次数
function HeroRecruitController:getFreeCount(id)
    local total = 0
    local count = 0
    for i,v in ipairs(self.DrawList or {}) do
        if id == v.drawId then
            total = atoi(v.totalFree)
            count = atoi(v.curFree)
            break
        end
        total = total + atoi(v.totalFree)
        count = count + atoi(v.curFree)
    end
    return total, math.max(0, total - count)
end

-- 获取提示配置，包括活动图标和免费次数
function HeroRecruitController:getTipConfig()
    local icon = nil
    local free = 0
    for i,v in ipairs(self.DrawList or {}) do
        if nil == icon then
            if string.isNilOrEmpty(v.keyHero) == false then
                local pic = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",v.keyHero,"pic")
                icon = string.format("%s.png", pic)
            end
        end

        free = free + atoi(v.curFree)
    end
    return icon, free
end

-- 视频抽奖
function HeroRecruitController:reqVideoRecruit(videoType)
    local videoTypeStr = tostring(videoType)
    local drawId = nil
    for i,v in ipairs(self.DrawList or {}) do
        local videoType = CCCommonUtilsForLua:call("getPropByIdGroup","general_draw_new_main",v.drawId,"videoType")
        if videoType == videoTypeStr then
            drawId = v.drawId
            break
        end
    end
    if string.isNilOrEmpty(drawId) == false then
        self:reqRecruit({drawId = drawId, count = 1, videoType = videoType})
    end
end

--[[ 抽奖
    drawNew.draw
    参数:
        drawId|string|奖池id
        count|int|抽奖次数，最大为10
        isVideo|bool|广告标记，1为广告，其他非广告
        videoType|int|广告类型
    返回:
        items|array|道具数组
            itemId|string|道具配置id
            count|int|道具数量
        heros|array|英雄数组
            heroId|string|英雄配置id
            lv|int|英雄等级
 ]]
 --isHundredContinuous 100抽显示方式不一致，需单独处理
function HeroRecruitController:reqRecruit(params,isHundredContinuous)
    if table.isNilOrEmpty(params) then
        return
    end
    local reqParams = {}
    table.insert(reqParams, {"drawId",CCString:create(params.drawId)})
    table.insert(reqParams, {"count",CCInteger:create(params.count)})
    if params.videoType then
        table.insert(reqParams, {"isVideo",CCBool:create(true)})
        table.insert(reqParams, {"videoType",CCInteger:create(params.videoType)})
    end
    utils.requestServer( "drawNew.draw", reqParams, nil, function ( tbl )
        require("game.controller.LuaAdController").getInstance():setData(tbl)

        local config = self:getConfig(tbl.infoDic.drawId)
        if table.isNilOrEmpty(config) == false then
            config.curFree = tbl.curFree
            config.count = tbl.count
        end
        
        if table.isNilOrEmpty(tbl.heros) == false then
            HeroManager.refreshInfo(tbl.heros)
        end

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tbl.infoDic.drawId), "recruitId")
        dict:setObject(CCString:create(tbl.curFree), "curFree")
        dict:setObject(CCString:create(tbl.count), "count")
        CCSafeNotificationCenter:postNotification("HeroRecruitCell:updateView", dict)
        tbl.isAssist = params.isAssist
         
        if isHundredContinuous then
            -- body
            tbl.isHundredContinuous = isHundredContinuous
        end
        local view = Drequire('game.hero.recruit.HeroRecruitResultView').create(tbl)
        PopupViewController:addPopupView(view)
	end )
end

--[[ 设置许愿奖励
    drawNew.setWishPool
    参数:
        drawId|string|那个奖池设置许愿
        wishHeroId|string|许愿的配数id
    返回:
        wishHeroId|string|许愿成功后的id ，<0表示没有设置
 ]]

 function HeroRecruitController:reqSetWishPool(params)
    local reqParams = {}
    table.insert(reqParams, {"drawId",CCString:create(params.drawId)})
    table.insert(reqParams, {"wishHeroId",CCString:create(params.wishHeroId)})

    utils.requestServer( "drawNew.setWishPool", reqParams, nil, function ( tbl )
        local str = params.wishHeroId == "-1" and "683887" or  "683885"
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(str))
        if not table.isNilOrEmpty(tbl) then
            tbl.drawId = params.drawId
            tbl.isUpdateData = true
            gNotifierCenter:trigger("HeroRecruitSetWishPool:refreshView", tbl)
        end
        
	end , true)
end

return HeroRecruitController
--[[
    魔法屋界面
]]

local MagicManager = require("game.magic.MagicManager")

MagicLuckDrawView = class("MagicLuckDrawView", function()
    return PopupBaseView:create()
end)
MagicLuckDrawView.__index = MagicLuckDrawView

local poolDialog = {
    [1] = "176756",--元素之力Ⅰ  
    [2] = "176758",--元素之力Ⅱ  
    [3] = "176757",--混沌之力Ⅰ
    [4] = "176759",--混沌之力Ⅱ
}

--magic_skill_rate表
local magic_pool_data = CCCommonUtilsForLua:getGroupByKey("magic_skill_rate")
local LuaAdController = require("game.controller.LuaAdController").getInstance()
------------------------------------------ MagicLuckDrawView：主界面 Start --------------------------------------------
function MagicLuckDrawView:create(cardIndex, poolIndex)
    local view = MagicLuckDrawView.new(cardIndex, poolIndex)
    Drequire("game.magic.LuckDraw.MagicLuckDrawView_ui"):create(view, 5)

    if view:initView() == false then
        return nil
    end
    return view
end

function MagicLuckDrawView:ctor(cardIndex, poolIndex)
    self.upPoolIndex = MagicLuckDrawController:getNormalMemory()
    self.downPoolIndex = MagicLuckDrawController:getSeniorMemory()

    if cardIndex and poolIndex then
        if cardIndex == 1 then
            self.upPoolIndex = poolIndex
        elseif cardIndex == 2 then
            self.downPoolIndex = poolIndex
        end
    end
end

function MagicLuckDrawView:initView()
    Dprint("MagicLuckDrawView:initView")
	if FunOpenController:isUnlock("fun_magicHouse", true) == false then
		return false
	end
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    self.normalOwnCount = 0
    self.seniorOwnCount = 0

    self.ui.m_normalPoolLabel:setString(getLang("169941"))  --奖池预览
    self.ui.m_normalLabel:setString(getLang("176407"))      
    self.ui.m_normal1Title:setString(getLang("176405"))     
    self.ui.m_normal1Free:setString(getLang("103672"))      --免费
    self.ui.m_normal10Title:setString(getLang("176406"))    

    self.ui.m_seniorPoolLabel:setString(getLang("169941"))  --奖池预览
    self.ui.m_seniorLabel:setString(getLang("176408"))      
    self.ui.m_senior1Title:setString(getLang("176405"))     
    self.ui.m_senior1Free:setString(getLang("103672"))      --免费
    self.ui.m_senior10Title:setString(getLang("176406"))    

    -- 底部描述
    self.ui.m_desc:setString(getLang("176418"))   
    -- 初始化
    MagicLuckDrawController.v_isReqing = 0
    --奖池分类抽奖开关
    if CCCommonUtilsForLua:isFunOpenByKey("magic_skill_reward") then
        self:changePoolState(1, self.upPoolIndex)
        self:changePoolState(2, self.downPoolIndex)
        self.ui.m_upTipsNode:setVisible(false)
        self.ui.m_downTipsNode:setVisible(false)
    else
        --加载魔法球特效
        self:changeMagicBool(1, self.upPoolIndex)
        self:changeMagicBool(2, self.downPoolIndex)
        self.ui.m_upArrowNode:setVisible(false)
        self.ui.m_downArrowNode:setVisible(false)
    end

    self.ui.m_nodeInfo1Buff:setVisible(true)
    self.ui.m_nodeInfo2Buff:setVisible(true)
    if CCCommonUtilsForLua:isFunOpenByKey('magic_skill_lv') then
        self.ui.m_labelHeroList:setString(getLang('176404'))   
        self.ui.m_nodeHeroList:setVisible(true)
    end
    -- self:refreshView()
    
    local frame = CCLoadSprite:call('getSF', 'BG_mofawu.png') 
    if frame then
        self.ui.m_bg:setSpriteFrame(frame)
    else
        local off_y = 178
        local apply_scale = 1.5
        for i=1,2 do
            local ts = CCLoadSprite:call("createSprite","activity_ad_beiyong.png")
            if ts then
                local ts_height = ts:getContentSize().height
                off_y = off_y + (ts_height/4 * (apply_scale  - 1))
                local t_oy = (i == 1 and off_y or -1 * off_y)
                ts:setPositionY(t_oy)
                ts:setScale(apply_scale)
                self.ui.m_bg:addChild(ts)
            end
        end
    end
    --背景pad适配
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_bg:setPositionY(450)
        self.ui.m_nodeBg:setPositionY(450)
        self.ui.m_nodeAni:setPositionY(450)
    end
    self:addMagicAnimation()

    --粒子效果
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local tblParticle = {
        {"mofashu_mianfei1",120,64},{"mofashu_mianfei2",222,40},{"mofashu_mianfei1",120,10},{"mofashu_mianfei2",22,40}
    }
    for i=1,2 do
        local tempNode = self.ui.m_normal1Node:getChildByTag(1)
        if i == 2 then
            tempNode = self.ui.m_senior1Node:getChildByTag(1)
        end
        for _,parInfo in pairs(tblParticle) do 
            if parInfo and #parInfo >= 3 then 
                local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[1])
                if particle then
                    tempNode:addChild(particle)
                    particle:setContentSize(99999,99999)
                    particle:setPosition(parInfo[2],parInfo[3])
                end
            end
        end
    end
    
    -- 初始化广告
    self.ui.m_nodeAdNormal:setVisible(false)
    self.ui.m_nodeAdSenior:setVisible(false)
    LuaAdController:initAd(AD_TYPE.MAGIC_DRAW_NORMAL)
    LuaAdController:initAd(AD_TYPE.MAGIC_DRAW_SENIOR)
    LuaAdController:getData({AD_TYPE.MAGIC_DRAW_NORMAL,AD_TYPE.MAGIC_DRAW_SENIOR})
    
    --请求研习数据
    local cmd = MagicLuckDrawInfoCmd.create()
    cmd:send()

    self:parepareMagicCardEntry()
    return true
end

function MagicLuckDrawView:parepareMagicCardEntry(  )
    local cardIns = require("game.activity.MagicDrawCard.MagicDrawCardMgr").getInstance()
    if cardIns:isOpen() then
        local tn = cardIns:getEntryIcon()
        if tn then
            local pa = self.ui.m_nodeHeroList:getParent()
            local px,py = self.ui.m_nodeHeroList:getPosition()
            local new_p = cc.p(px,py - 85)
            tn:setPosition(new_p)
            pa:addChild(tn)
        end
    end
end

function MagicLuckDrawView:addMagicAnimation()
    local tblPics = {
        {self.ui.m_sprBook2,"magic_book2.png",0,0,1.0},   --book2
        {self.ui.m_sprStone4,"magic_stone4.png",0,0,1.0}, --stone4
        {self.ui.m_sprStone8,"magic_stone8.png",0,0,1.0}, --stone8
        {self.ui.m_sprStone6,"magic_stone6.png",0,0,1.0}, --stone6
        {self.ui.m_sprStone1,"magic_stone1.png",0,0,1.0}, --stone1
        {self.ui.m_sprStone5,"magic_stone5.png",0,0,1.0}, --stone5
        {self.ui.m_sprStone3,"magic_stone3.png",0,0,1.0}, --stone5
        {self.ui.m_sprStone7,"magic_stone7.png",0,0,1.0}, --stone7
        {self.ui.m_sprStone2,"magic_stone2.png",0,0,1.0}, --stone2
        {self.ui.m_sprBook1,"magic_book1.png",0,0,1.0},

    }

    local tblAni = {
        {2.0,0,-5,2.0,0,5},     --book2
        {2.0,0,-5,2.0,0,5},     --stone4
        {2.0,0,5,2.0,0,-5},     --stone8
        {2.0,0,-5,2.0,0,5},     --stone6
        {2.0,0,5,2.0,0,-5},     --stone1
        {2.0,0,5,2.0,0,-5},     --stone5
        {2.0,0,-5,2.0,0,5},     --stone3
        {2.0,0,-5,2.0,0,5},     --stone7
        {2.0,0,-5,2.0,0,5},     --stone2
        {2.0,0,5,2.0,0,-5},--书
    }

    for k, picInfo in pairs(tblPics) do 
        local sprPic = CCLoadSprite:call("createSprite", picInfo[2])
        if sprPic then 
            sprPic:setPosition(picInfo[3], picInfo[4])
            sprPic:setScale(picInfo[5])
            picInfo[1]:addChild(sprPic)

            local aniArray = tblAni[k]
            if aniArray and #aniArray >= 6 then
                local moveBy = cc.MoveBy:create(aniArray[1], ccp(aniArray[2], aniArray[3]))
                local moveRBy = cc.MoveBy:create(aniArray[4], ccp(aniArray[5], aniArray[6]))
                local fadeAction = cc.Sequence:create(moveBy, moveRBy)
                local fadeForever = cc.RepeatForever:create(fadeAction)
                sprPic:runAction(fadeForever)
            end
        end
    end
end

-- 刷新界面
function MagicLuckDrawView:refreshView()
    local now = GlobalData:call("getTimeStamp")
    Dprint("MagicLuckDrawView:refreshView now="..now..' | '..MagicLuckDrawController.v_normalFreeTime)

    -- 普通招募
    if MagicLuckDrawController.v_normalTotalCount > 0 then   -- 当总次数大于0，才显示剩余次数
        self.ui.m_normalRemain:setString(getLang("169942")..tostring(MagicLuckDrawController.v_normalRemainCount))       --进入剩余购买次数:
    else
        self.ui.m_normalRemain:setVisible(false)
        self.ui.m_normalLabel:setPositionY(self.ui.m_normalLabel:getPositionY() * 0.75)
    end

    self:setNormalFree()
    if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd")==false then
        if MagicLuckDrawController.v_normalFreeCurCount < MagicLuckDrawController.v_normalFreeTotalCount and MagicLuckDrawController.v_normalFreeTime > now then
            if self.m_normalScheduleId then
                self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
            end
            self.m_normalScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateNormalLeftTime() end, 1, false)
        end
    end
    -- 普通招募卡  212587
    local infoNormal = ToolController:call("getToolInfoForLua", MagicLuckDrawController.ITEMID_NORMAL)
    if infoNormal then
        self.normalOwnCount = infoNormal:call("getCNT")
    end

    self.ui.m_normalOwn:setString(getLang("176413", self.normalOwnCount))     
    self.ui.m_normal1Cost:setString(tostring(MagicLuckDrawController.v_normal1Cost))
    if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") then
        self.ui.m_normal10Cost:setString(tostring(MagicLuckDrawController.v_normal10Cost - (MagicLuckDrawController.v_normalFreeTotalCount - MagicLuckDrawController.v_normalFreeCurCount)))
    else
        self.ui.m_normal10Cost:setString(tostring(MagicLuckDrawController.v_normal10Cost))
    end
    -- 高级招募
    if MagicLuckDrawController.v_seniorTotalCount > 0 then   -- 当总次数大于0，才显示剩余次数
        self.ui.m_seniorRemain:setString(getLang("169942")..tostring(MagicLuckDrawController.v_seniorRemainCount))       --进入剩余购买次数:
    else
        self.ui.m_seniorRemain:setVisible(false)
        self.ui.m_seniorLabel:setPositionY(self.ui.m_seniorLabel:getPositionY() * 0.75)
    end
    self:setSeniorFree()
    if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd")==false then
        if MagicLuckDrawController.v_seniorFreeCurCount < MagicLuckDrawController.v_seniorFreeTotalCount and MagicLuckDrawController.v_seniorFreeTime > now then
            if self.m_seniorScheduleId then
                self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
            end
            self.m_seniorScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateSeniorLeftTime() end, 1, false)
        end
    end

    -- 刷新广告
	local _isNormalCanPlay = LuaAdController:isCanPlay(AD_TYPE.MAGIC_DRAW_NORMAL)
    local _isSeniorCanPlay = LuaAdController:isCanPlay(AD_TYPE.MAGIC_DRAW_SENIOR)
	if _isNormalCanPlay and _isSeniorCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateAd() end, 1, false)
	end

    -- 高级招募卡  212588
    local infoSenior = ToolController:call("getToolInfoForLua", MagicLuckDrawController.ITEMID_SENIOR)
    if infoSenior then
        self.seniorOwnCount = infoSenior:call("getCNT")
    end
    self.ui.m_seniorOwn:setString(getLang("176414", self.seniorOwnCount))   
    self.ui.m_senior1Cost:setString(tostring(MagicLuckDrawController.v_senior1Cost))
    if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") then
        self.ui.m_senior10Cost:setString(tostring(MagicLuckDrawController.v_senior10Cost - (MagicLuckDrawController.v_seniorFreeTotalCount - MagicLuckDrawController.v_seniorFreeCurCount)))
    else
        self.ui.m_senior10Cost:setString(tostring(MagicLuckDrawController.v_senior10Cost))
    end
end

-- 更新普通招募剩余时间
function MagicLuckDrawView:updateNormalLeftTime(  )
    local now = LuaController:call("getTimeStamp")
    local diffTime = MagicLuckDrawController.v_normalFreeTime - now
    if diffTime > 0 then
        self.ui.m_normalFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
    else
        self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
        self:setNormalFree()
    end 
end

-- 设置普通招募免费标签
function MagicLuckDrawView:setNormalFree(  )
    Dprint("MagicLuckDrawView:setNormalFree")
    if (MagicLuckDrawController.v_normalRemainCount > 0 and MagicLuckDrawController.v_normalFreeCurCount < MagicLuckDrawController.v_normalFreeTotalCount) then
        local now = LuaController:call("getTimeStamp")
        local diffTime = MagicLuckDrawController.v_normalFreeTime - now
        Dprint("MagicLuckDrawView:setNormalFree diffTime=",diffTime)
        if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd")==false and diffTime > 0 then
            self.ui.spr_nomalBg:setVisible(true)
            self.ui.m_normalFreeTitle:setVisible(true)
            self.ui.m_normalFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
            self.ui.m_normal1Icon:setVisible(true)
            self.ui.m_normal1Cost:setVisible(true)
            self.ui.m_normal1Free:setVisible(false)
            self.ui.m_normal1Node:getChildByTag(1):setVisible(false)
            return
        else
            self.ui.spr_nomalBg:setVisible(true)
            self.ui.m_normalFreeTitle:setVisible(true)
            self.ui.m_normalFreeTitle:setString(getLang("169946")..tostring(MagicLuckDrawController.v_normalFreeTotalCount - MagicLuckDrawController.v_normalFreeCurCount).."/"..tostring(MagicLuckDrawController.v_normalFreeTotalCount))
            self.ui.m_normal1Icon:setVisible(false)
            self.ui.m_normal1Cost:setVisible(false)
            self.ui.m_normal1Free:setVisible(true)
            self.ui.m_normal1Node:getChildByTag(1):setVisible(true)
            return
        end
    end

    self.ui.spr_nomalBg:setVisible(false)
    self.ui.m_normalFreeTitle:setVisible(false)
    self.ui.m_normal1Icon:setVisible(true)
    self.ui.m_normal1Cost:setVisible(true)
    self.ui.m_normal1Free:setVisible(false)
    self.ui.m_normal1Node:getChildByTag(1):setVisible(false)
end

-- 更新高级招募剩余时间
function MagicLuckDrawView:updateSeniorLeftTime(  )
    local now = LuaController:call("getTimeStamp")
    local diffTime = MagicLuckDrawController.v_seniorFreeTime - now
    if diffTime > 0 then
        self.ui.m_seniorFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
    else
        self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
        self:setSeniorFree()
    end 
end

-- 设置高级招募免费标签
function MagicLuckDrawView:setSeniorFree(  )
    Dprint("MagicLuckDrawView:setSeniorFree")
    if (MagicLuckDrawController.v_seniorRemainCount > 0 and MagicLuckDrawController.v_seniorFreeCurCount < MagicLuckDrawController.v_seniorFreeTotalCount) then
        local now = LuaController:call("getTimeStamp")
        local diffTime = MagicLuckDrawController.v_seniorFreeTime - now
        if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd")==false and diffTime > 0 then
            self.ui.spr_senirBg:setVisible(true)
            self.ui.m_seniorFreeTitle:setVisible(true)
            self.ui.m_seniorFreeTitle:setString(getLang("169936", CC_SECTOA(diffTime)))
            self.ui.m_senior1Icon:setVisible(true)
            self.ui.m_senior1Cost:setVisible(true)
            self.ui.m_senior1Free:setVisible(false)
            self.ui.m_senior1Node:getChildByTag(1):setVisible(false)
            return
        else
            self.ui.spr_senirBg:setVisible(true)
            self.ui.m_seniorFreeTitle:setVisible(true)
            self.ui.m_seniorFreeTitle:setString(getLang("169946")..tostring(MagicLuckDrawController.v_seniorFreeTotalCount - MagicLuckDrawController.v_seniorFreeCurCount).."/"..tostring(MagicLuckDrawController.v_seniorFreeTotalCount))
            self.ui.m_senior1Icon:setVisible(false)
            self.ui.m_senior1Cost:setVisible(false)
            self.ui.m_senior1Free:setVisible(true)
            self.ui.m_senior1Node:getChildByTag(1):setVisible(true)
            return
        end
    end 

    self.ui.spr_senirBg:setVisible(false)
    self.ui.m_seniorFreeTitle:setVisible(false)
    self.ui.m_senior1Icon:setVisible(true)
    self.ui.m_senior1Cost:setVisible(true)
    self.ui.m_senior1Free:setVisible(false)
    self.ui.m_senior1Node:getChildByTag(1):setVisible(false)
end

-- 普通招募：奖池预览
function MagicLuckDrawView:onClickBtnNormalRewardPool(  )
    Dprint("MagicLuckDrawView:onClickBtnNormalRewardPool")
    MagicLuckDrawController:openRewardPool( MagicLuckDrawController.TYPE_NORMAL ,self.upPoolIndex)
end

-- 普通招募：招募1次
function MagicLuckDrawView:onClickBtnNormal1(  )
    -- --免费抽卡一次之后主场景再刷新  未免费抽之前 停止刷新 保持状态
    -- checkMagicLuckyDrawTips(true)
    
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Draw_normal"))
    
    -- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
    if (MagicLuckDrawController.v_normalTotalCount < 0 or MagicLuckDrawController.v_normalRemainCount >= MagicLuckDrawController.v_normal1Cost) then
        local function draw()
            -- 如果拥有卡数量大于花费，直接抽卡
            if self.normalOwnCount >= MagicLuckDrawController.v_normal1Cost then
                MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_NORMAL, 1, self.upPoolIndex)
            else
                local now = LuaController:call("getTimeStamp")
                local diffTime = MagicLuckDrawController.v_normalFreeTime - now
                if MagicLuckDrawController.v_normalFreeCurCount < MagicLuckDrawController.v_normalFreeTotalCount and (CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") or diffTime <= 0) then
                    MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_NORMAL, 1, self.upPoolIndex)
                else    
                    -- 当前非免费，并且卡不足
                    self:buyCard(MagicLuckDrawController.ITEMID_NORMAL)
                end
            end
        end
        self:checkDrawTip(draw, true)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))      --剩余次数不足
    end 
end

-- 普通招募：招募10次
function MagicLuckDrawView:onClickBtnNormal10(  )
    Dprint("MagicLuckDrawView:onClickBtnNormal10")
    -- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
    if (MagicLuckDrawController.v_normalTotalCount < 0 or MagicLuckDrawController.v_normalRemainCount >= MagicLuckDrawController.v_normal10Cost) then
        local function draw()
            if self.normalOwnCount >= MagicLuckDrawController.v_normal10Cost then
                MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_NORMAL, 10, self.upPoolIndex)
            else
                local _freeCount = MagicLuckDrawController.v_normalFreeTotalCount - MagicLuckDrawController.v_normalFreeCurCount
                _freeCount = math.max(_freeCount, 0)
                if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") and self.normalOwnCount >= MagicLuckDrawController.v_normal10Cost - _freeCount then
                    MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_NORMAL, 10, self.upPoolIndex)
                else
                    -- 拥有卡不足
                    self:buyCard(MagicLuckDrawController.ITEMID_NORMAL)
                end
            end  
        end
        self:checkDrawTip(draw, true)       
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))      --剩余次数不足
    end 
end

-- 高级招募：奖池预览
function MagicLuckDrawView:onClickBtnSeniorRewardPool(  )
    Dprint("MagicLuckDrawView:onClickBtnSeniorRewardPool")
    MagicLuckDrawController:openRewardPool( MagicLuckDrawController.TYPE_SENIOR ,self.downPoolIndex)
end

-- 高级招募：招募1次
function MagicLuckDrawView:onClickBtnSenior1(  )
    -- --免费抽卡一次之后主场景再刷新  未免费抽之前 停止刷新 保持状态
    -- checkMagicLuckyDrawTips(true)
    
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Draw_senior"))
    -- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
    if (MagicLuckDrawController.v_seniorTotalCount < 0 or MagicLuckDrawController.v_seniorRemainCount >= MagicLuckDrawController.v_senior1Cost) then
        local function draw()
            -- 如果拥有卡数量大于花费，直接抽卡
            if self.seniorOwnCount >= MagicLuckDrawController.v_senior1Cost then
                MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_SENIOR, 1, self.downPoolIndex)
            else
                local now = LuaController:call("getTimeStamp")
                local diffTime = MagicLuckDrawController.v_seniorFreeTime - now
                -- 如果当前还有免费次数，并且倒计时为0，直接抽卡
                if MagicLuckDrawController.v_seniorFreeCurCount < MagicLuckDrawController.v_seniorFreeTotalCount and (CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") or diffTime <= 0) then
                    MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_SENIOR, 1, self.downPoolIndex)
                else    
                    -- 当前非免费，并且卡不足
                    self:buyCard(MagicLuckDrawController.ITEMID_SENIOR)
                end
            end
        end
        self:checkDrawTip(draw, false)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))      --剩余次数不足
    end
    
end

-- 高级招募：招募10次
function MagicLuckDrawView:onClickBtnSenior10(  )
    Dprint("MagicLuckDrawView:onClickBtnSenior10")
    -- 如果今日抽卡总次数小于0（不限次），或者剩余次数大于花费就可以抽卡
    if (MagicLuckDrawController.v_seniorTotalCount < 0 or MagicLuckDrawController.v_seniorRemainCount >= MagicLuckDrawController.v_senior10Cost) then
        local function draw()
            if self.seniorOwnCount >= MagicLuckDrawController.v_senior10Cost then
                MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_SENIOR, 10, self.downPoolIndex)
            else
                local _freeCount = MagicLuckDrawController.v_seniorFreeTotalCount - MagicLuckDrawController.v_seniorFreeCurCount
                _freeCount = math.max(_freeCount, 0)
                if CCCommonUtilsForLua:isFunOpenByKey("no_magic_cd") and self.seniorOwnCount >= MagicLuckDrawController.v_senior10Cost - _freeCount then
                    MagicLuckDrawController:reqLuckDraw(MagicLuckDrawController.ITEMID_SENIOR, 10, self.downPoolIndex)
                else
                    -- 拥有卡不足
                    self:buyCard(MagicLuckDrawController.ITEMID_SENIOR)
                end
            end    
        end
        self:checkDrawTip(draw, false)     
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))      --剩余次数不足
    end 
end

function MagicLuckDrawView:checkDrawTip(callback, up)
    local now = GlobalData:call("getTimeStamp")
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local markTime = CCUserDefault:sharedUserDefault():getIntegerForKey("MagicLuckDrawTip" .. uid, 0)
    if now > markTime then
        local name = up and self.ui.m_upPoolLabel:getString() or self.ui.m_downPoolLabel:getString()
        local view = Drequire("game.magic.LuckDraw.MagicLuckDrawTipView"):create(name, callback)
        PopupViewController:addPopupView(view)
    else
        if callback then callback() end
    end
end

function MagicLuckDrawView:onClickInfo2( ... )
    MyPrint("MagicLuckDrawView:onClickInfo2")
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawProbability"):create(2)
    PopupViewController:call("addPopupView", view)
end


function MagicLuckDrawView:onClickInfo1( ... )
    MyPrint("MagicLuckDrawView:onClickInfo1")
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawProbability"):create(1)
    PopupViewController:call("addPopupView", view)
end

-- 购买物品：卡
function MagicLuckDrawView:buyCard( itemid )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemid) -- 跳转魔法屋
    PopupViewController:call("addPopupView", view)
end

function MagicLuckDrawView:onClickHeroList(  )
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_Draw_book"))
    local view = Drequire("game.magic.book.MagicBookView"):create()
    PopupViewController:addPopupInView(view)
end

function MagicLuckDrawView:onEnter()
    self:showArrowAni()
    Dprint("MagicLuckDrawView:onEnter")
    -- 显示右侧金币按钮
    self = tolua.cast(self, "PopupBaseView")
    -- 设置半透明层位置
    self:call("setModelLayerPosition", self.ui.m_baseNode:getPosition())
    
    -- 设置标题
    self.ui.m_labelTitle:setString(getLang("176403"))

    local t = tolua.cast(self, "cc.Node")
    local function onRefresh( ref )
        self:refreshView()
    end

    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "magic.luckdraw.refresh")
    registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshView, "LuaAdController:adsFinishPreload")
    self:refreshView()

end

function MagicLuckDrawView:onExit()
    Dprint("MagicLuckDrawView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.luckdraw.refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
    if self.m_normalScheduleId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_normalScheduleId)
    end 
    if self.m_seniorScheduleId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_seniorScheduleId)
    end 
    if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	end
end

function MagicLuckDrawView:getGuideNode(key)
    if key == "Magic_Draw_normal" then -- 抽一张普通
        return self.ui.m_normal1Btn
    elseif key == "Magic_Draw_senior" then -- 抽一张高级
        return self.ui.m_senior1Btn
    elseif key == "Magic_Draw_book" then -- 魔典
        return self.ui.m_magicBookBtn
    end
end

--播放奖池选择箭头动画
function MagicLuckDrawView:showArrowAni()
    local function addParticle(sp)
        local node = cc.Node:create()
        for i = 0, 2 do
            local particle = ParticleController:call("createParticle", "England_"..i)
            if particle then
                node:addChild(particle)
            end
        end
        node:setPosition(16, 20)
        node:setScale(0.5)
        sp:removeAllChildren()
        sp:addChild(node)
    end

    --type: 0/渐变向左  1/渐变向右
    local function createActionByType(type,spr)
        local end_pos
        local start_pos
        if type == 0 then
            end_pos = ccp(-140,0)
            start_pos = ccp(-115,0)
        else
            end_pos = ccp(140,0)
            start_pos = ccp(115,0)
        end
        local move_to = cc.MoveTo:create(1,end_pos)
        local move_back = cc.MoveTo:create(0.6,start_pos)
        local seq = cc.Sequence:create(move_to, move_back)
        local rep = cc.RepeatForever:create(seq)
        spr:stopAllActions()
        spr:runAction(rep)
        addParticle(spr)
    end

    createActionByType(0,self.ui.m_up_arrow1)
    createActionByType(1,self.ui.m_up_arrow2)
    createActionByType(0,self.ui.m_down_arrow1)
    createActionByType(1,self.ui.m_down_arrow2)
end

function MagicLuckDrawView:onClickUpRight( )
    if self.upPoolIndex < MagicLuckDrawController.v_normalPoolSize then
        self.upPoolIndex = self.upPoolIndex + 1       
    else
        self.upPoolIndex = 1
    end
    self:changePoolState(1,self.upPoolIndex)  
end

function MagicLuckDrawView:onClickUpLeft( )
    if self.upPoolIndex > 1 then
        self.upPoolIndex = self.upPoolIndex - 1        
    else
        self.upPoolIndex = MagicLuckDrawController.v_normalPoolSize
    end
    self:changePoolState(1,self.upPoolIndex)
end

function MagicLuckDrawView:onClickDownRight( )
	if self.downPoolIndex < MagicLuckDrawController.v_seniorPoolSize then
        self.downPoolIndex = self.downPoolIndex + 1         
    else
        self.downPoolIndex = 1
    end    
    self:changePoolState(2,self.downPoolIndex)
end

function MagicLuckDrawView:onClickDownLeft( )
	if self.downPoolIndex > 1 then
        self.downPoolIndex = self.downPoolIndex - 1               
    else
        self.downPoolIndex = MagicLuckDrawController.v_seniorPoolSize
    end    
    self:changePoolState(2,self.downPoolIndex)
end

function MagicLuckDrawView:onClickBtnBack()
    PopupViewController:call("removeAllPopupView")
end

function MagicLuckDrawView:changePoolState(type,index)
    if type == 1 then
        self.ui.m_upPoolLabel:setString(getLang(poolDialog[index]))
    elseif type ==  2 then
        local _index = self.downPoolIndex + MagicLuckDrawController.v_normalPoolSize
        self.ui.m_downPoolLabel:setString(getLang(poolDialog[_index]))
    end
    self:changeMagicBool(type,index)
    self:changeBg(type,index)
end

function MagicLuckDrawView:changeMagicBool(type,index)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local magicBoolSpr = {        
        {normal={self.ui.m_sprRedBall1,-5,0,0.8}, senior={self.ui.m_sprGreenBall,0,0,1.0}},
        {normal={self.ui.m_sprGreenBall1,-5,0,1.0}, senior={self.ui.m_sprRedBall,0,0,0.8}},
        {normal={self.ui.m_sprBlueBall1,0,0,1.0}, senior={self.ui.m_sprPurple2Ball,0,0,1.0}},
        {normal={self.ui.m_sprPurpleBall1,-5,0,0.8}, senior={self.ui.m_sprBlueBall,0,0,1.0}},
        {normal={self.ui.m_sprGoldBall1,0,0,1.0}, senior={self.ui.m_sprGoldBall,0,0,1.0}},        
    }
    local particleTbl={
        mofakuang_3 = {{"mofa_hong1.plist",85,85},{"mofa_hong2.plist",85,85}},
        mofakuang_1 = {{"mofa_lv2.plist",100,100}},--{"mofa_lv2.plist",100,100}
        mofakuang_4 = {{"mofa_lan1.plist",85,85},{"mofa_lan2.plist",85,85}},
        mofakuang_2 = {{"mofa_zi.plist",85,85},{"mofa_zi1.plist",85,85}},
        mofakuang_5 = {{"mofa_huang.plist",85,85}},    
    }

    local tblAni = {
        {2.0,0,-15,2.0,0,15},--球
        {2.0,0,15,2.0,0,-15},
        {2.0,0,-15,2.0,0,15},
        {2.0,0,-15,2.0,0,15},
        {2.0,0,15,2.0,0,-15},
    }
    local posInfo
    for k,v in pairs(magic_pool_data or {}) do
        if v.type == tostring(type) and v.index == tostring(index) then
            posInfo = string.split(v.para1,"|")
        end
    end

    if posInfo == nil then
        return
    end
   
    local function addPoolSpr(type)
        local defaultFrameName = "item611.png"
        local defaultBgFrameName = "chengjiu02.png"
        for k,v in pairs(posInfo or {}) do
            local sprInfo = string.split(v,";")
            local pos_index = tonumber(sprInfo[3]) or -1
            if pos_index <= 0 then
                dump("error!!! check XML....")
                return
            end
            local spr
            local scale
            local position
            local particleInfo
            if type == 1 then
                spr = magicBoolSpr[pos_index].normal[1]
                position = ccp(magicBoolSpr[pos_index].normal[2],magicBoolSpr[pos_index].normal[3])
                scale = magicBoolSpr[pos_index].normal[4]
                particleInfo = particleTbl[sprInfo[1]]
            elseif type == 2 then
                spr = magicBoolSpr[pos_index].senior[1]
                position = ccp(magicBoolSpr[pos_index].senior[2],magicBoolSpr[pos_index].senior[3])
                scale = magicBoolSpr[pos_index].senior[4]
                particleInfo = particleTbl[sprInfo[1]]
            end
            spr:stopAllActions()
            spr:removeAllChildren()
            local baseNode = cc.Node:create()
            spr:addChild(baseNode)              
            -- local spr_bg = CCLoadSprite:createSprite(sprInfo[1]..".png")
            local spr_bg = getSafeSprite(sprInfo[1]..".png",defaultBgFrameName)
            if spr_bg then
                spr_bg:setPosition(position)
                spr_bg:setScale(scale)                        
                baseNode:addChild(spr_bg)
            end

            local magic_icon = getSafeSprite(sprInfo[2]..".png",defaultFrameName)
            -- local magic_icon = CCLoadSprite:createSprite(sprInfo[2]..".png")
            if magic_icon then
                magic_icon:setPosition(position)                
                CCCommonUtilsForLua:setSpriteMaxSize(magic_icon, 65, true)
                magic_icon:setScale(magic_icon:getScale()*scale)
                baseNode:addChild(magic_icon)
            end
            local particleNode = cc.Node:create()
            particleNode:setPosition(position)
            baseNode:addChild(particleNode)
            for i,parInfo in pairs(particleInfo or {}) do
                local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[1])
                if particle then
                    -- particle:setPosition(parInfo[2],parInfo[3])
                    particleNode:addChild(particle)
                end
            end
            
            local aniArray = tblAni[pos_index]
            if aniArray and #aniArray >= 6 then
                local moveBy = cc.MoveBy:create(aniArray[1], ccp(aniArray[2], aniArray[3]))
                local moveRBy = cc.MoveBy:create(aniArray[4], ccp(aniArray[5], aniArray[6]))
                local fadeAction = cc.Sequence:create(moveBy, moveRBy)
                local fadeForever = cc.RepeatForever:create(fadeAction)
                baseNode:runAction(fadeForever)
            end           
        end
    end
    
    addPoolSpr(type)
end

function MagicLuckDrawView:changeBg(type,index)
    local spr = nil
    local contentSize = cc.size(0, 0)
    local sprFrame = nil
    if type == 1 then
        spr = self.ui.m_normalSpr
        sprFrame = CCLoadSprite:call("getSF", string.format("BG_mofawu_normal_%d.png", index))
        contentSize = self.ui.m_normalBg:getContentSize()
    else
        spr = self.ui.m_seniorSpr
        sprFrame = CCLoadSprite:call("getSF", string.format("BG_mofawu_senior_%d.png", index))
        contentSize = self.ui.m_seniorBg:getContentSize()
    end
    if spr and sprFrame then
        spr:setSpriteFrame(sprFrame)
        spr:setScaleX(contentSize.width/spr:getContentSize().width+0.1)
        spr:setScaleY(contentSize.height/spr:getContentSize().height+0.1)
    end
end

-- 更新广告倒计时
function MagicLuckDrawView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()

	local _adNormal,_adSenior = LuaAdController:getDataByTypes(AD_TYPE.MAGIC_DRAW_NORMAL,AD_TYPE.MAGIC_DRAW_SENIOR)
	if _adNormal and _adNormal.open > 0 and _adNormal.cur < _adNormal.max then
		self.ui.m_nodeAdNormal:setVisible(true)
		self.ui.m_btnAdNormal:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAdNormal:setString(format_time(_offset))
		else
			self.ui.m_labelAdNormal:setString(string.format('%d/%d', _adNormal.max - _adNormal.cur, _adNormal.max))
		end
	else
		self.ui.m_nodeAdNormal:setVisible(false)
	end

	if _adSenior and _adSenior.open > 0 and _adSenior.cur < _adSenior.max then
		self.ui.m_nodeAdSenior:setVisible(true)
		self.ui.m_btnAdSenior:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAdSenior:setString(format_time(_offset))
		else
			self.ui.m_labelAdSenior:setString(string.format('%d/%d', _adSenior.max - _adSenior.cur, _adSenior.max))
		end
	else
		self.ui.m_nodeAdSenior:setVisible(false)
	end
	if self.ui.m_nodeAdNormal:isVisible() == false and self.ui.m_nodeAdSenior:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

-- 普通招募：播放视频广告
function MagicLuckDrawView:onClickBtnAdNormal()
    local view = Drequire("game.CommonPopup.commonAdView"):create(AD_TYPE.MAGIC_DRAW_NORMAL)
    PopupViewController:addPopupView(view)
    MagicLuckDrawController:setCurPool(self.upPoolIndex)
	-- LuaAdController:playVideo(AD_TYPE.MAGIC_DRAW_NORMAL)
end
-- 高级招募：播放视频广告
function MagicLuckDrawView:onClickBtnAdSenior()
    local view = Drequire("game.CommonPopup.commonAdView"):create(AD_TYPE.MAGIC_DRAW_SENIOR)
    PopupViewController:addPopupView(view)
    MagicLuckDrawController:setCurPool(self.downPoolIndex)
	-- LuaAdController:playVideo(AD_TYPE.MAGIC_DRAW_SENIOR)
end
return MagicLuckDrawView
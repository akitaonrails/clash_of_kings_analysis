--[[ 
	英雄抽卡奖励英雄
	2017.12.26	Awen
 ]]
local HeroManager = require("game.hero.HeroManager")

HeroLuckDrawRewardHeroView = class("HeroLuckDrawRewardHeroView", function()
    return PopupBaseView:create()
end)
HeroLuckDrawRewardHeroView.__index = HeroLuckDrawRewardHeroView

local HERO_SUBTYPE = {
    "ICON_leixingtubiao_quanbu.png",
    "ICON_leixingtubiao_zhandou.png",
    "ICON_leixingtubiao_fazhan.png",
    "ICON_leixingtubiao_fuzhu.png",
}
------------------------------------------ HeroLuckDrawRewardHeroView Start --------------------------------------------
function HeroLuckDrawRewardHeroView.create( heroid, isNewHero )
	local view = HeroLuckDrawRewardHeroView.new()
	Drequire("game.hero.LuckDraw.HeroLuckDrawRewardHeroView_ui"):create(view, 0)
	if view:initView( heroid, isNewHero ) == false then
		return nil
	end
  	return view
end

function HeroLuckDrawRewardHeroView:initView( heroid, isNewHero )
	-- Dprint("HeroLuckDrawRewardHeroView:initView ", heroid, isNewHero)
	CCLoadSprite:call("doResourceByCommonIndex", 3, true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")

    local heroInfo = HeroManager.getHeroInfoById(heroid)
    -- 名称
	self.ui.m_labelName:setString(getLang(tostring(heroInfo.name)))
	-- tip
	if not isNewHero then
		if heroInfo and heroInfo.draw_id then
			local list = string.split(tostring(heroInfo.draw_id), ';')
			if list and #list >= 2 then
				-- 169954=已拥有该英雄，自动转换为该英雄的招募卡x{0}
				self.ui.m_tip:setString(getLang('169954', tostring(list[2])))
            end
		end
	end

    -- 英雄图
    local heroNodePosY = self.ui.m_hero:getPositionY()
    local viewSize = self:getContentSize()
    local height = viewSize.height - heroNodePosY - 60
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
       	height = viewSize.height - heroNodePosY - 40
	end
	height = height - 100
    self.m_spriteHero = HeroManager.createHeroBody(heroid, height, false)
	self.v_heroBaseScale = self.m_spriteHero:getScale()
	self.ui.m_hero:addChild(self.m_spriteHero)

    local totalcnt = heroInfo:getMaxStar()
    local totalw = 60 * (totalcnt - 1)
    local StarCell = myRequire("game.hero.NewUI.HeroStarCell")
    for i=1,totalcnt do
        local cell = StarCell.create(heroid, i)
        if cell then
            self.ui.m_nodeStar:addChild(cell)
            cell:setPositionX(-totalw * 0.5 + (i - 1) * 60)
        end
    end

	-- subtype
	local subtype = atoi(heroInfo.subtype)
    if subtype > 0 then
    	local pic = HERO_SUBTYPE[subtype + 1]
    	frame = CCLoadSprite:call('getSF', pic)
    	if frame then
    		local spr = CCLoadSprite:createSprite(pic)
    		if spr then
    			self.ui.m_subtype:addChild(spr)
    		end
    	end
    end

	-- 设置特效
    local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi2')
    if particle1 then
    	self.ui.m_nodeParticle1:removeAllChildren()
    	self.ui.m_nodeParticle1:addChild(particle1)
    end    
    local particle2 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukaxingxing1')
    if particle2 then
    	self.ui.m_nodeParticle2:removeAllChildren()
    	self.ui.m_nodeParticle2:addChild(particle2)
    end    
    local particle3 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi2')
    if particle3 then
    	self.ui.m_nodeParticle3:removeAllChildren()
    	self.ui.m_nodeParticle3:addChild(particle3)
    end    
    local particle4 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukalizi1')
    if particle4 then
    	self.ui.m_nodeParticle4:removeAllChildren()
    	self.ui.m_nodeParticle4:addChild(particle4)
    end
    local particle5 = callItSelfCallFunc(LuaController, "createParticleForLua", 'particle/choukayanwu2')
    if particle5 then
    	self.ui.m_nodeParticle5:removeAllChildren()
    	self.ui.m_nodeParticle5:addChild(particle5)
    end
	-- 初始化
	self.m_spriteHero:setScale(3 * self.v_heroBaseScale)
	self.m_spriteHero:setOpacity(0)
	self.ui.m_nodeTop:setVisible(false)
	self.ui.m_nodeInfo:setVisible(false)
	self.ui.m_okBtn:setScale(0)
	self.ui.m_shareBtn:setVisible(false)
	self.ui.m_shareBtn:setScale(0)
    return true
end

--检查能否截图分享
function HeroLuckDrawRewardHeroView:checkCanShare()
    local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("obtain_hero")
    if not canShare then
        return
	end
	CCLoadSprite:call("loadDynamicResourceByName", "Common_share_face")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("180189"))
    self.ui.m_shareBtn:setVisible(true)
end

function HeroLuckDrawRewardHeroView:onEnter()
	--动画只播放一次
	self._hasOnEnter = self._hasOnEnter or nil
	if self._hasOnEnter then
		return
	end
	self._hasOnEnter = true
	Dprint("HeroLuckDrawRewardHeroView:onEnter")
	self = tolua.cast(self, "PopupBaseView")

	-- 动画：英雄图
	self.m_spriteHero:runAction(cc.Sequence:create(cc.Spawn:create(
		cc.EaseSineIn:create(cc.ScaleTo:create(0.3, self.v_heroBaseScale)),
		cc.FadeIn:create(0.5)
	)))

	self.ui.m_nodeTop:runAction(cc.Sequence:create(
		cc.MoveBy:create(0, cc.p(0, -100)),
		cc.Show:create(),
		cc.MoveBy:create(0.3, cc.p(0, 100)),
		cc.ScaleTo:create(0.2, 1.2),
		cc.ScaleTo:create(0.1, 1)
	))
	
	-- 动画：名字及星级
	self.ui.m_nodeInfo:runAction(cc.Sequence:create(
		cc.DelayTime:create(0.8),
		cc.Show:create()
	))

	-- 动画：按钮
	self.ui.m_okBtn:runAction(cc.Sequence:create(
		cc.DelayTime:create(1.2),
		cc.EaseSineIn:create(cc.ScaleTo:create(0.3, 1.2))
	))
	--分享按钮
	self:checkCanShare()
	self.ui.m_shareBtn:runAction(cc.Sequence:create(		
		cc.DelayTime:create(1.2),
		cc.EaseSineIn:create(cc.ScaleTo:create(0.3, 1.2))
	))
end

function HeroLuckDrawRewardHeroView:onClickBtnDraw(  )
	self:onClickBtnOK()
	
	local itemid = HeroLuckDrawController.ITEMID_NORMAL
	local curCount = HeroLuckDrawController.v_normalCurCount
	local totalCount = HeroLuckDrawController.v_normalTotalCount
	local remainCount = HeroLuckDrawController.v_normalRemainCount
    -- 获取当前拥有的卡数
	local ownCount = 0
	local infoNormal = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_NORMAL)
	if infoNormal then
		ownCount = infoNormal:call("getCNT")
	end

	if HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_SENIOR then
		itemid = HeroLuckDrawController.ITEMID_SENIOR
		curCount = HeroLuckDrawController.v_seniorCurCount
		totalCount = HeroLuckDrawController.v_seniorTotalCount
		remainCount = HeroLuckDrawController.v_seniorRemainCount

		local infoSenior = ToolController:call("getToolInfoForLua", HeroLuckDrawController.ITEMID_SENIOR)
		if infoSenior then
			ownCount = infoSenior:call("getCNT")
		end
	end

	if (totalCount < 0 or remainCount >= HeroLuckDrawController.v_curNum) then
		-- 如果拥有卡数量大于花费，直接抽卡
		if ownCount >= HeroLuckDrawController.v_curNum then
			HeroLuckDrawController:reqLuckDraw(itemid, HeroLuckDrawController.v_curNum)
		else
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemid))
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))		--剩余次数不足
	end	
end

function HeroLuckDrawRewardHeroView:onClickBtnOK(  )
	PopupViewController:call("removePopupView", self)
	CCSafeNotificationCenter:postNotification("hero_luckdraw_reward_refresh",nil)
end

-- 获取引导结点
function HeroLuckDrawRewardHeroView:getGuideNode( key )
	Dprint("HeroLuckDrawRewardHeroView:getGuideNode", key)
	if key == 'LUA_luckdrawHero_ok' then
		return self.ui.m_nodeGuide
	end
end

function HeroLuckDrawRewardHeroView:onClickShareBtn()
	self.ui.m_shareBtn:setEnabled(false)
	performWithDelay(self.ui.m_shareBtn, function() self.ui.m_shareBtn:setEnabled(true) end, 1)
	local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    gameShareCtl:recordSceneWithKey("obtain_hero")
end

return HeroLuckDrawRewardHeroView
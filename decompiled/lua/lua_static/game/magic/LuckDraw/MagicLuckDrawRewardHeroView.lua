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


    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_okBtn, getLang("101274"))
    self.ui.m_drawTitle:setString(getLang('169943'))
    self.ui.m_cost:setString(tostring(HeroLuckDrawController.v_curNum))
    if HeroLuckDrawController.v_curNum == 10 then
    	self.ui.m_freeTitle:setVisible(false)
    	self.ui.m_free:setVisible(false)
    end
    if HeroLuckDrawController.v_curType == HeroLuckDrawController.TYPE_SENIOR then
    	local frame = CCLoadSprite:call('getSF', 'hero_luckdraw_senior.png')
    	if frame then
    		self.ui.m_icon:setSpriteFrame(frame)
    	end
    end
    
    local heroInfo = HeroManager.getHeroInfoById(heroid)

    -- 名称
	self.ui.m_name:setString(getLang(tostring(heroInfo.name)))
	-- tip
	if not isNewHero then
		if heroInfo and heroInfo.draw_id then
			local list = string.split(tostring(heroInfo.draw_id), ';')
            if list and #list >= 2 then
				self.ui.m_tip:setString(getLang('169954', tostring(list[2])))
            end
		end
	end
    -- 背景
    local frame = CCLoadSprite:call("getSF", 'hero_bg_0.png')
    if frame  then
    	local spr = CCLoadSprite:call("createSprite", 'hero_bg_0.png')
    	spr:setScale(2.0)
    	self.ui.m_bg:addChild(spr)
    end   	

    -- 半透明层
    local translucentLayer = cc.LayerColor:create(cc.c4b(0,0, 0, 127))
	translucentLayer:setContentSize(cc.Director:getInstance():getIFWinSize())
	translucentLayer:ignoreAnchorPointForPosition(false)
    self.ui.m_bg:addChild(translucentLayer)

    -- 英雄图
	local height = cc.Director:getInstance():getIFWinSize().height - 500
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        height = 852 - 500
    end

    local spriteHero = HeroManager.createHeroBody(heroid, height, false)
	self.ui.m_hero:addChild(spriteHero)

	-- 
	frame = CCLoadSprite:call('getSF', 'newHero2_bg_3.png')
	if frame then
	local spr = CCLoadSprite:call("createSprite", 'newHero2_bg_3.png')
		spr:setScale(1.8)
    	self.ui.m_bgName:addChild(spr)
	end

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

    -- 更新动态资源
	frame = CCLoadSprite:call('getSF', 'hero_luckdraw_3.png')
	if frame then
		local sprLeft = CCLoadSprite:createSprite('hero_luckdraw_3.png')
		if sprLeft then
			sprLeft:setFlipX(true)
			self.ui.m_nameLeft:addChild(sprLeft)
		end
		local sprRight = CCLoadSprite:createSprite('hero_luckdraw_3.png')
		if sprRight then
			self.ui.m_nameRight:addChild(sprRight)
		end
	end

	-- 按钮
	frame = CCLoadSprite:call('getSF', 'senior_btn.png')
	if frame then
		self.ui.m_btnDraw:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
		self.ui.m_btnDraw:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
		self.ui.m_btnDraw:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
	end
	frame = CCLoadSprite:call('getSF', 'normal_btn.png')
	if frame then
		self.ui.m_okBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
		self.ui.m_okBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
		self.ui.m_okBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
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

    return true
end


function HeroLuckDrawRewardHeroView:onEnter()
	Dprint("HeroLuckDrawRewardHeroView:onEnter")
	self = tolua.cast(self, "PopupBaseView")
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

return HeroLuckDrawRewardHeroView
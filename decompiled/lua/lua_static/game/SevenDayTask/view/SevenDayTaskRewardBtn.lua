
-- 页面上给的英雄奖励按钮
local SevenDayTaskRewardBtn = class("SevenDayTaskRewardBtn",cc.Node)

-- 参数类型
-- {
--     hero = "afdfas" --英雄动画
--     status = 1 --领取按钮状态 1 未领取 ， 2 已领取，3 未解锁
-- }
function SevenDayTaskRewardBtn:create(params, animNode)
    local view = SevenDayTaskRewardBtn.new()
    Drequire("game.SevenDayTask.view.SevenDayTaskRewardBtn_ui"):create(view, 0)
    if view:initView(params, animNode) then
        return view
    else
    	return nil
    end
end

function SevenDayTaskRewardBtn:initView(params, animNode)
    self.data = params
    self:updateAnim(animNode)
    self:updateView()
    return true
end

function SevenDayTaskRewardBtn:updateAnim(animNode)
    --此处更新spine动画
    -- local _animationObj = self:createAnimation("sk_"..self.data.hero ..".atlas", self.data.hero ..".json")
    local atlasfile = "sk_"..self.data.hero.anim.filename ..".atlas"
    local jsonfile = self.data.hero.anim.filename ..".json"
    local _animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if _animationObj then
        animNode:addChild(_animationObj)
        _animationObj:setScale(self.data.hero.anim.scale)
        _animationObj:setPosition(self.data.hero.anim.position)
        -- _animationObj:setPosition(ccp(150,100))
        _animationObj:setAnimation(0, "animation", true)
    end

    --除了更新动画，这里再更新一下和动画对应的静态头像图片
    CCLoadSprite:call("loadDynamicResourceByName", self.data.hero.heroGroup)  
    self.ui.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", self.data.hero.heroSpr..".png"))
    self.ui.m_spr:setScale( self.data.hero.heroScale )
    self.ui.m_spr:setPositionX( self.data.hero.heroX )
    self.ui.m_spr:setPositionY( self.data.hero.heroY )
end

function SevenDayTaskRewardBtn:updateView()
    if self.data.status == 3 then 
        self.ui.m_getRewardBtn:setVisible(false)
        return 
    end

    self.ui.m_getRewardBtn:setVisible(true)
    if self.data.status == 2 then
        self.ui.m_getRewardBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("101312")) -- 101312=已领取
    else
        self.ui.m_getRewardBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("101313")) -- 101313=领取
    end
end

function SevenDayTaskRewardBtn:updateData(data)
    self.data = data
    self:updateView()
end

function SevenDayTaskRewardBtn:onGetTouch()
    --领取英雄的奖励
    SevenDayTaskController.getInstance():getEvent():emit({data={rewardId=1}, eventType = "getHeroReward"}) 
end

return SevenDayTaskRewardBtn
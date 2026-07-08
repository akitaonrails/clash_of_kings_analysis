-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 奖励页面

local SmashGoldCoinsConfirm = class("SmashGoldCoinsConfirm", PopupBaseView)

function SmashGoldCoinsConfirm:ctor(params, pareIns)
    utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsConfirm.ccbi",0,nil,true,
    {'onClickPush', 'onClickShop', 'onCloseBtnClick'})
    self.m_pareIns = pareIns
	self:initView(params)
    self:registerTouchFuncs()
end

function SmashGoldCoinsConfirm:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SmashGoldCoins.SmashGoldCoinsMgr").getInstance()
    end
    return self.m_mgrIns
end

function SmashGoldCoinsConfirm:initView(params)
    self.m_data = params
    self:initStaticTxt()
    self:initAnimAndParNode()
    self.m_inShowResult = true
    self.ui.m_numTxt:setString(getLang('52511229', params.addNum))
    if self.m_pareIns:checkPushMulitTimes() then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPush, getLang('52511235'))
    end
end

--特殊特效动画在这里添加
function SmashGoldCoinsConfirm:initAnimAndParNode( )
    local animaObj = utils.createSpine( 'SmashGoldCoinsShine_face','animation' )
    if animaObj then
        self.ui.m_animNode:addChild(animaObj)
    end
    local specialNum = self:getMgrIns():getCurDataMem("specialNum")
    if atoi(self.m_data.addNum) >= atoi(specialNum) then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
        local plistPath = rootPath.."skinparticle/"
        local particle = ParticleController:call("createParticleForLua", plistPath.."goldcoin_coloredpaper.plist")
        if particle then 
            particle:setContentSize(cc.size(99999,99999))
            particle:setScale(1.5)
            self.ui.m_animNode:addChild(particle)
        end
    end
end

function SmashGoldCoinsConfirm:initStaticTxt()
    local buttonTextArr = {
        {self.ui.m_btnPush, getLang('52511228')},
        {self.ui.m_btnShop, getLang('52511225')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function SmashGoldCoinsConfirm:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function SmashGoldCoinsConfirm:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) and not self.m_inShowResult then
        self.touchType = 1
    end
    return true
end

function SmashGoldCoinsConfirm:onTouchMoved(x, y)
end

function SmashGoldCoinsConfirm:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function SmashGoldCoinsConfirm:onClickPush(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) or self.m_inShowResult then
        return
    end
    self:closeSelf()
    self.m_pareIns:delayShowConfimPush()
end

function SmashGoldCoinsConfirm:onClickShop(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:closeSelf()
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsNewShop"):create()
    PopupViewController:addPopupView(view)
end

function SmashGoldCoinsConfirm:onCloseBtnClick()
    self:closeSelf()
end

function SmashGoldCoinsConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function SmashGoldCoinsConfirm:onEnter()
    local tAct = utils.getDelayAction( 0.5, function (  )
        self.m_inShowResult = false
    end )
    self:runAction(tAct)
end

function SmashGoldCoinsConfirm:onExit()
end

return SmashGoldCoinsConfirm
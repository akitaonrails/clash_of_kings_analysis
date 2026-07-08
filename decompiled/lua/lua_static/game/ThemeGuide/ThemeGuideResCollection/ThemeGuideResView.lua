-- @Author: yanwei
-- @Date: 2022-02-24 16:44:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-24 16:44:08
-- pve 战斗界面
local ThemeGuideResView = class('ThemeGuideResView', PopupBaseView)
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()
function ThemeGuideResView:create(movePos,id)
    local view = ThemeGuideResView.new()
    Drequire("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResView_ui"):create(view, 1)
    if view:initView(movePos,id) then
        return view
    end
end



function ThemeGuideResView:initView(movePos,id)
     
    self.movePos = movePos
    local  subConfig = ThemeGuideCtl :getSubConfigById(id)
    self.resType = subConfig.gotype_para

    local  state,_config = ThemeGuideResController:getCollectState(self.resType)
    self.config =  _config
    -- self:call("setModelLayerOpacity", 0)desc

    local des = self.config.des or "684346"
    self.ui.m_pLabelDes:setString(getLang(des))
    self.ui.m_labelTitle:setString(getLang(self.config.name))
    self.ui.m_pLabelResName:setString(getLang(self.config.name))
   -- self.ui.m_pNodeRes:se
    --self.config.level
    self.ui.m_pLabelLevel:setString(getLang("684353").."max")
    self.ui.m_pLabelLevel:setVisible(false)
    self.ui.m_pLabelSpeed:setString(getLang("684344")..":"..self.config.production)
    self.ui.m_pLabelMax:setString(getLang("684345")..":".. self.config.max_storage)
    local picFrame = CCLoadSprite:call("getSF", subConfig.activity_icon..".png")

    if picFrame then
        local  pic = cc.Sprite:createWithSpriteFrame(picFrame)
        -- pic:setScale(2)
        self.ui.m_pNodeRes:addChild(pic)
    end 

    self:updateSpriteBg()
    return true
end

function ThemeGuideResView:onClickBtnBack()
    self:call("closeSelf")
end 
function ThemeGuideResView:updateSpriteBg()
    -- body
--    local  _wf = 0.5
--    local  _hf = 0.8
   
--    self.ui.m_pSpriteBg:setAnchorPoint(cc.p(0.5,0.5))
--    self.ui.m_pSpriteBg:setRotation(90)

--    local WinSize = cc.Director:getInstance():getIFWinSize()
--    local scale = WinSize.height/960

--    self.ui.m_pSpriteBg:setScale(6*scale)
--    self.ui.m_pSpriteBg:setPosition(cc.p(WinSize.width * _wf,WinSize.height * _hf))


end
function ThemeGuideResView:onClickBack()
    PopupViewController:call("goBackPopupView")
end

function ThemeGuideResView:unscheduleSelf()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function ThemeGuideResView:getRGBAProtocols(  )
    local tmpVec = self.ui.m_mainNode:getChildren()
    for i = 1,#tmpVec do
        local fadeIn = cc.FadeIn:create(0.5);
        tmpVec[i]:runAction(fadeIn)
    end
end

function ThemeGuideResView:onEnter()

end

function ThemeGuideResView:onExit()

end

return ThemeGuideResView
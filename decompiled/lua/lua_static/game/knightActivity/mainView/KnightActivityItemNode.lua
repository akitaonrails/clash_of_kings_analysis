--@Description: 骑士系统子活动Icon

local KnightActivityItemNode = class("KnightActivityItemNode",cc.Node)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
function KnightActivityItemNode:create(controller)
    local node = KnightActivityItemNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"KnightActivityItemNode.ccbi",0,nil,true,{"onClickSelf"})
    node:initNode(controller)
    return node
end

function KnightActivityItemNode:initNode( controller )
    self.mainCtl = require("game.knightActivity.KnightActivityController"):getInstance()
    self._controller = controller
    self.m_index = self._controller:getObjIndex()   
    self.ui.m_orderLbl:setString(tostring(self.m_index + 1))
    -- local openSt = self._controller:checkOpen() and " opening" or " close"
    self.ui.m_nameLbl:setString(self._controller:getObjName())--..openSt)
    local hasPass = self.m_index < self.mainCtl._currentIndex
    local notOpen = self.m_index > self.mainCtl._currentIndex
    self.ui.m_hasPassSpr:setVisible(hasPass)
    local iconName = self._controller:getIconName()
    local sf = utils.getSafeSpriteFrame(iconName,"monthcard_icon.png")
    self.ui.m_iconSpr:setSpriteFrame(sf)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_iconSpr, notOpen)
    self:setArrowAni()
    self.ui.m_redDotSpr:setVisible(self._controller:getRedDotNum()>0)
end

function KnightActivityItemNode:onClickSelf( )
    local id = self._controller:getObjId()
    if self.m_index <= self.mainCtl._currentIndex then
        self.mainCtl:openScoreViewById(self._controller:getObjId())
    else
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("102517"))
    end
end

function KnightActivityItemNode:setArrowAni( )
    if self.m_index ~= self.mainCtl._currentIndex then
        self.ui.m_arrowSpr:setVisible(false)
        return
    end
    self.ui.m_arrowSpr:setVisible(true)
    local moveBy = cc.MoveBy:create(0.75, ccp(0, 15))
    local moveRBy = cc.MoveBy:create(0.75, ccp(0, -15))
    local fadeAction = cc.Sequence:create(moveBy, moveRBy)
    local fadeForever = cc.RepeatForever:create(fadeAction)
    self.ui.m_arrowSpr:runAction(fadeForever)
    
    --添加特效和动画
    self.ui.m_aniNode:removeAllChildren()
    --plist
    local params = {}
    params.parNode = self.ui.m_aniNode    
    params.tblParticles = {"knight_kaohelizi.plist"}
    params.tblPositions = {ccp(0,0)}   
    createParticlesNode(params)
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_KnightActSelect.atlas" 
    local skin_json = rootPath .. "sk_KnightActSelect.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if cktx then
        	cktx:setToSetupPose()
            cktx:setAnimation(0, "animation", true)            
            self.ui.m_aniNode:addChild(cktx)
        end
    end
end

function KnightActivityItemNode:onEnter( )
    self:updateRedDot()
    self:registerUpdate()
    registerScriptObserver(self,self.updateRedDot,KnightActConstData.NOTIFI.updateRedDotNum)
end

function KnightActivityItemNode:onExit( )
    self:unregisterUpdate()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateRedDotNum)
end

function KnightActivityItemNode:updateRedDot( )
    self.ui.m_redDotSpr:setVisible(self._controller:getRedDotNum()>0)
end

function KnightActivityItemNode:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function KnightActivityItemNode:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightActivityItemNode:update(t)
    local startTime = self._controller:getStartTime()
    local lessTime = startTime - getTimeStamp()
    if lessTime <= 0 then
        self:unregisterUpdate()
        return
    end
    self.ui.m_nameLbl:setString(self._controller:getObjName().." : "..CC_SECTOA(lessTime))
end

return KnightActivityItemNode
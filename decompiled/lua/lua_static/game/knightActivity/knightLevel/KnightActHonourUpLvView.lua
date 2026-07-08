local KnightActHonourUpLvView = class("KnightActHonourUpLvView",PopupBaseView)

function KnightActHonourUpLvView:ctor( )
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActHonourUpLvView.ccbi",5,nil,true,{"onClickCloseBtn"})
    self:initView() 
end

function KnightActHonourUpLvView:initView()
    self.controller = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    local uid = PlayerInfoController:getUid()
    local key = uid.."_KnightAct_LevelUp"
    local oldLevel = cc.UserDefault:getInstance():getIntegerForKey(key, 1)
    local level = self.controller:getRankLevel() * 1000 + self.controller:getRankSubLevel()
    if oldLevel ~= level then
        cc.UserDefault:getInstance():setIntegerForKey(key, level)
        cc.UserDefault:getInstance():flush()
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_closeBtn,getLang("confirm"))
    local successDialog = "682141"
    local upLevel = 1
    if level == 1001 then 
        --定级
        self.upType = 1
        upLevel = self.controller:getRankSubLevel()
    elseif level - oldLevel > 500 then 
        --晋级
        self.upType = 2
        successDialog = "682143"
        upLevel = 1
    else  
        --普通升级
        self.upType = 3
        successDialog = "682142"
        upLevel = level - oldLevel
    end
    local props = self.controller:getRankProps()
    local iconName = props.pic
    if not string.isNilOrEmpty(iconName) then
        self.ui.m_iconNode:removeAllChildren()
        local pic = CCLoadSprite:call("createSprite", iconName..".png")
        self.ui.m_iconNode:addChild(pic)
    end    
    -- self.ui.m_tipsLbl1:setString(getLang("682140"))
    self.ui.m_tipsLbl2:setString(getLang(successDialog))
    
    self.ui.m_roundLbl:setString(getLang(props.name).." +"..self.controller:getRankSubLevel())
    --上期分数不再显示
    -- self.ui.m_propLbl1:setString(getLang("682166"))
    -- self.ui.m_propLbl1_1:setString("+"..self.controller:getCurrentScore())
    self.ui.m_propLbl2:setString(getLang("682167"))
    self.ui.m_propLbl2_1:setString("+"..upLevel)
    self.ui.m_propsNode:setVisible(false)
    self.ui.m_successNode:setVisible(false)
    self:showAni()
end

function KnightActHonourUpLvView:showAni()
    --动画结束
    local function showProps()
        self.ui.m_successNode:setVisible(true)
        self.ui.m_tipsLbl2:setPosition(ccp(0,-70))
        local move_to = cc.MoveTo:create(0.25,ccp(0,-20))
        local func = cc.CallFunc:create(function()
            self.ui.m_propsNode:setVisible(true)           
        end)
        self.ui.m_tipsLbl2:runAction(cc.Sequence:create(move_to,func))
    end

    --动画进场
    local function spineBegin()
        --特效
        self.ui.m_particleNode:removeAllChildren()
        local parName
        local animationName = "rank_"..self.controller:getRankLevel().."_sg"
        if self.controller:getRankLevel() <= 5  then
            parName = {"knight_liangdian1.plist","knight_liangdian1.plist","knight_shine_1.plist"}
        else
            parName = {"knight_liangdian2.plist","knight_liangdian2.plist","knight_shine_2.plist"}
        end
        local params = {}
        params.parNode = self.ui.m_particleNode    
        params.tblParticles = parName
        params.tblPositions = {ccp(-230,0),ccp(230,-10),ccp(0,0)}   
        createParticlesNode(params)

        self.ui.m_aniNode:removeAllChildren()
        self.ui.m_bgAniNode:removeAllChildren()
        --箭头
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath .. "sk_KnightActLevelUp.atlas" 
        local skin_json = rootPath .. "sk_KnightActLevelUp.json"
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                -- animationObj:setPosition(0,-150)
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, "animation", false)
                animationObj:registerSpineEventHandler(
                function(event) 
                    showProps()
                end, 
                spEventType.SP_ANIMATION_COMPLETE)         
                self.ui.m_bgAniNode:addChild(animationObj)
            end
        else
            --没有资源就直接弹出
            showProps()
        end
        --扫光条
        skin_file = rootPath .. "sk_KnightRankLight.atlas" 
        skin_json = rootPath .. "sk_KnightRankLight.json"
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if cktx then
                cktx:setToSetupPose()
                cktx:setAnimation(0, animationName, true)            
                self.ui.m_aniNode:addChild(cktx)
            end
        end
    end

    --图标
    local function showIcon()
        self.ui.m_iconNode:setScale(2)
        local scale_to = cc.EaseExponentialOut:create(cc.ScaleTo:create(0.25,1,1)) 
        local func = cc.CallFunc:create(
            function()
                spineBegin()
            end
        )
        self.ui.m_iconNode:runAction(cc.Sequence:create(scale_to,func))
    end

    showIcon()  
end

function KnightActHonourUpLvView:onClickCloseBtn( )
    PopupViewController:call("goBackPopupView")
end

function KnightActHonourUpLvView:onEnter( )
    
end

function KnightActHonourUpLvView:onExit( )
    
end

return KnightActHonourUpLvView
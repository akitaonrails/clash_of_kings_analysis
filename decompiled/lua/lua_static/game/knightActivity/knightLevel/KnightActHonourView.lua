local KnightActHonourView = class("KnightActHonourView",PopupBaseView)

local prinessIcon = "Icon_knight_confer_gz.png"
local knightIcon = "Icon_knight_confer_qs.png"

--@desc:achItemInfo不为空，领取成就奖励
function KnightActHonourView:ctor(achItemInfo)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActHonourView.ccbi",5,nil,true,{"onClickShare","onClickClose","onClickRwd"})
    if achItemInfo then
        self.m_achItemInfo = achItemInfo
    end
    self:initView()
end

function KnightActHonourView:initView( )
    self.controller = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    self.ui.m_titleTxt:setString(getLang("682145"))
    self.ui.m_downNode:setVisible(false)
    registerTouchHandler(self)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.pName = playerInfo:getProperty("name")
    local ymd = CCCommonUtilsForLua:call("timeStampToYMD", getWorldTime())
    if self.m_achItemInfo then
        --682188={0}，{1}晋升为{2}
        local title = getLang(self.m_achItemInfo.name)
        self.ui.m_tipsLbl:setString(getLang("682188",self.pName,ymd,title))
    else
        --682154={0}\n{1}受封为骑士
        self.ui.m_tipsLbl:setString(getLang("682154",self.pName,ymd))
        local uid = PlayerInfoController:getUid()
        local key = uid.."_KnightAct_Honnur"
        cc.UserDefault:getInstance():setIntegerForKey(key, 1)
        cc.UserDefault:getInstance():flush()
    end
    
    self.m_index = 0
    --107098=分享
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("107098"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRwdBtn, getLang("682185"))
    
    self.ui.m_continueLbl:setString(getLang("682153"))
    self:continueNext()
end

function KnightActHonourView:continueNext()
    local function show_in()        
        if self.m_index > 1 then
            self.ui.m_talkLbl:setColor(cc.c3b(201,180,116))
        else
            self.ui.m_talkLbl:setColor(cc.c3b(251,244,223))
        end
        self.ui.m_talkLbl:setOpacity(0)
        -- self.ui.m_talkLbl:setPosition(ccp(0,-100))
        local fade_in = cc.FadeIn:create(0.75)
        local move_on = cc.MoveTo:create(1,ccp(0,0))
        local spwan = cc.Spawn:create(fade_in,move_on)
        return spwan 
    end

    local function hide_out()        
        -- self.ui.m_talkLbl:setPosition(ccp(0,0))
        local fade_out = cc.FadeOut:create(0.55)
        local move_on = cc.MoveTo:create(0.75,ccp(0,100))
        local spwan = cc.Spawn:create(fade_out,move_on)
        return spwan
    end

    local function knightTalk(text)
        self.ui.m_talkLbl:stopAllActions()
        local func1 = cc.CallFunc:create(function()
            self.ui.m_talkLbl:setPosition(ccp(0,0))
        end)
        local func2 = cc.CallFunc:create(function()
            self.ui.m_talkLbl:setPosition(ccp(0,-100))          
            self.ui.m_talkLbl:setString(text)
        end)
        local hide_out = hide_out()
        local show_in = show_in()
        local delay = cc.DelayTime:create(0.75)
        local seq = cc.Sequence:create(func1,hide_out,func2,show_in,delay)
        return seq
    end
    local actionTbl = {
        [1] = function ( )
            local sf = CCLoadSprite:call("getSF",prinessIcon)
            if sf then
                self.ui.m_rankIcon:setSpriteFrame(sf)
            end            
                        
            if self.m_achItemInfo then
                --682187={0}，恭喜你晋升为{1}
                local text = getLang("682187",self.pName,getLang(self.m_achItemInfo.name))
                self.ui.m_talkLbl:setString(text) 
            else
                --682148={0}\n从今日起，你成为荣耀的骑士！
                local text = getLang("682148",self.pName)
                self.ui.m_talkLbl:setString(text)
            end
            local action = show_in()
            self.ui.m_talkLbl:setPosition(ccp(0,-100))
            self.ui.m_talkLbl:runAction(action)
        end,
    
        [2] = function()
            local sf = CCLoadSprite:call("getSF",knightIcon)
            if sf then
                self.ui.m_rankIcon:setSpriteFrame(sf)
            end
            local seq1 = knightTalk(getLang("682150"))
            local seq2 = knightTalk(getLang("682151"))
            local seq3 = knightTalk(getLang("682152"))
            self.ui.m_talkLbl:runAction(cc.Sequence:create(seq1,seq2,seq3))
        end,
        [3] = function()
            self.ui.m_continueNode:setVisible(false)
            self.ui.m_talkNode:setVisible(false)
            self.ui.m_downNode:setVisible(true)
            self.ui.m_spineNode:removeAllChildren()
            if self.m_achItemInfo then
                self.ui.m_getRwdBtn:setVisible(true)
                self.ui.m_logoSpr:setVisible(false)
                self.ui.m_downNode:removeChildByName("knightIcon")
                local iconNmae = self.m_achItemInfo.icon .. ".png"
                local icon = utils.getSafeSprite(iconNmae,"ICON_tupo.png")
                self.ui.m_downNode:addChild(icon)
                icon:setName("knightIcon")
                CCCommonUtilsForLua:setSpriteMaxSize(icon, 50, true)
                icon:setPosition(0,40)
                return
            end
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local skin_file = rootPath .. "sk_KnightActLogo.atlas" 
            local skin_json = rootPath .. "sk_KnightActLogo.json"
            if cc.FileUtils:getInstance():isFileExist(skin_file) 
                and cc.FileUtils:getInstance():isFileExist(skin_json) 
                then
                local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
                if cktx then
                    cktx:setToSetupPose()
                    cktx:setAnimation(0, "idle", false)
                    local function CallBack(event)
                        self.ui.m_spineNode:removeAllChildren()
                    end
                    cktx:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)          
                    self.ui.m_spineNode:addChild(cktx)
                end
            end
        end
    }
    self.m_index  = self.m_index + 1
    if actionTbl[self.m_index] then
        actionTbl[self.m_index]()
    end
end

function KnightActHonourView:onClickShare( )
    self.ui.m_shareBtn:setVisible(false)
    local nodeSize = self.ui.m_rootNode:getContentSize()  
    local texture = cc.RenderTexture:create(nodeSize.width,nodeSize.height-100,2,21)
    texture:beginWithClear(0,0,0,1)
    self.ui.m_rootNode:visit()
    texture:endToLua()

    local fileName = table.concat( {"KnightActHonourView_record",".png"})
    local m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName
    
    local function savePic( )        
        texture:saveToFile(fileName,false)
    end    
    local function openShareView()
        self.ui.m_shareBtn:setVisible(true)     
        local view = Drequire("game.CommonPopup.CommonShareView"):create(3, "", m_picPath, nil, "KnightActHonourView")
        if view and view:hasAnyShareChannel() then
            PopupViewController:addPopupView(view)
        end
    end
    local callFunc1 = cc.CallFunc:create(savePic)
    local callFunc2 = cc.CallFunc:create(openShareView)
    local delay = cc.DelayTime:create(0.2)
    local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
    self.ui.m_rootNode:runAction(seq) 
end

function KnightActHonourView:onEnter( )
    self.ui.m_shareBtn:setVisible(true)
    self:setTitleName(getLang("682147"))
end

function KnightActHonourView:onExit( )
end

function KnightActHonourView:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        return true
    end
end

function KnightActHonourView:onTouchMoved(x,y)
    
end

function KnightActHonourView:onTouchEnded(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self:continueNext()
    end
end

function KnightActHonourView:onClickClose()
    if self.m_achItemInfo and not self.hasReqRwd then
        self:onClickRwd()  
    end
    PopupViewController:call("goBackPopupView")    
end

function KnightActHonourView:onClickRwd()
    if self.m_achItemInfo and (not self.m_achItemInfo.isReward and self.m_achItemInfo.state) then
        self.controller:getAchievementRwd(self.m_achItemInfo.id)
    end
    self.hasReqRwd = true
    self.ui.m_getRwdBtn:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRwdBtn, getLang("682186"))
end

return KnightActHonourView
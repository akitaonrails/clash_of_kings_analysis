--@Description: 骑士活动内容界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-26 17:32:33

local KnightActLevelView = class("KnightActLevelView",cc.Layer)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local AchievementPageCell = class("AchievementPageCell",
	function()
		return CCTableViewCell:new()
	end
)
local achievementItem = Drequire("game.knightActivity.knightLevel.AchievementPageItem")

function KnightActLevelView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", KnightActConstData.dynamicRes.honour)
    local view = KnightActLevelView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KnightActLevelView.ccbi",0,viewSize,true,{"onClickHonourBtn","onClickHistoryBtn","onClickStoreBtn"})
    if view:initView(viewSize) then
        return view
    end
end

function KnightActLevelView:initView(viewSize)
    self.controller = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()    
    self.controller:reqBaseData()       
    self:initLayout()
    self.ui.m_honourBtnLbl:setString(getLang("682145"))
    self.ui.m_historyBtnLbl:setString(getLang("115813"))
    self.ui.m_storeBtnLbl:setString(getLang("682120"))
    self.ui.m_historyNode:setVisible(false)
    return true
end

function KnightActLevelView:initLayout( )
    --上方显示区域
    local viewSize = self.ui.m_listNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    self.scrollView = scrollView
    if viewSize.height > 440 then
        self.scrollView:setTouchEnabled(false)
    end
    self.ui.m_contentNode:retain()
    self.ui.m_contentNode:removeFromParent()
    self.scrollView:addChild(self.ui.m_contentNode)
    self.ui.m_contentNode:release()
    self.ui.m_contentNode:setPosition(ccp(0,0))
    self.scrollView:setContentSize(cc.size(640,440))
    self.scrollView:setContentOffset(ccp(0,viewSize.height - 440))
end

function KnightActLevelView:addPageList()
    self.hasInitPage = true
    self.ui.m_pageListNode:removeAllChildren()
    --下方区域
    self.m_data = self.controller:getAchievementData()
    self.m_curPageIndex = 1
    local listSize = self.ui.m_pageListNode:getContentSize()
    local function createFunc(index)
        if index >= 0 and index < #self.m_data then
            return AchievementPageCell.new(self.m_data[index+1],listSize)
        end
    end

    local function refreshFunc(cell, index)
        cell:setData(self.m_data[index+1])
    end

    local function cellMoveEvent(cell, index)
        self.m_curPageIndex = index + 1
        self:refreshAchmentView()
    end

    --TableViewPage 
    self.m_tableViewList = require("game.utility.TableViewCircle").new({
        size = listSize,--cc.size(900,listSize.height),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.m_data,
        cellSize    = listSize,--cc.size(900,listSize.height),
    })
    self.ui.m_pageListNode:addChild(self.m_tableViewList)

    --yebiao
    self.ui.m_lineNode:removeAllChildren() 
    local position_x = 0    
    local OFFSET_X = 50
    for k,v in ipairs(self.m_data) do
        local spr_bg = CCLoadSprite:createSprite("knight_tab_2.png")
        spr_bg:setPosition(ccp(position_x,0))
        spr_bg:setTag(k)
        self.ui.m_lineNode:addChild(spr_bg)        
        position_x = position_x + OFFSET_X
    end
    self.select_spr = CCLoadSprite:createSprite("knight_tab_1.png")
    self.select_spr:setPosition(ccp(0,0))        
    self.select_spr:setVisible(true)
    self.ui.m_lineNode:addChild(self.select_spr)
    self.ui.m_lineNode:setPositionX(self.ui.m_lineNode:getPositionX() - OFFSET_X/2 * (#self.m_data - 1))
end

function KnightActLevelView:refreshAchmentView( )
    local spr_bg = self.ui.m_lineNode:getChildByTag(self.m_curPageIndex)
    if spr_bg then
        self.select_spr:setPosition(spr_bg:getPosition())
    end
end

function KnightActLevelView:onEnter( )
    self:checkHasShowLvUpView()
    registerScriptObserver(self,self.refreshView,KnightActConstData.NOTIFI.updateLevelView)
end

function KnightActLevelView:onExit( )
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.updateLevelView)
    self:unregisterUpdate()
end

function KnightActLevelView:refreshView( )
    self:addSpineAndParticle()
    if not self.hasInitPage then
        self:addPageList()
    end
    if self.controller:getRankLevel() <= 0 then
        --未定级        
        self:setUnRankInfo()
    else
        self:setRankInfo()
        local showHonour = self:checkHasShowHonourView()
        if not showHonour then
            self:checkHasShowLvUpView()
        end
    end

    --682170=骑士成就{0}/{1}
    local h,t = self.controller:getCurrentAchNum(),self.controller:getTotalAchNum()
    self.ui.m_rankStateLbl:setString(getLang("682170",h,t))
end

function KnightActLevelView:setUnRankInfo( )
    self.ui.m_rankLbl:setString(getLang("682156"))
    local text = getLang("682157").."\n" --=首次参与考核，将进行定级。请领主大人积极参与：
    local data = self.controller.m_firstUpgradeArray
    --682158=荣誉积分{0}，定级{1}\n
    for k,v in ipairs(data) do
        local level = atoi(v.level)
        local subLevel = atoi(v.subLevel) 
        local prop = self.controller:getXMLRankInfoByLevel(level,subLevel)
        local name = getLang(prop.name).."+"..subLevel
        text = text .. getLang("682158",v.needScore,name)
    end
    self.ui.m_rankTipLbl:setString(text)
end

function KnightActLevelView:setRankInfo( )    
    --已定级
    local props = self.controller:getRankProps()
    local subLv = self.controller:getRankSubLevel()
    self.ui.m_rankLbl:setString(getLang(props.name).."+"..subLv)
    -- self.ui.m_rankTipLbl:setString(getLang(props.condition_desc))
    local picName = props.pic
    local picName2 = props.pic2
    local sf = CCLoadSprite:call("getSF",picName..".png")
    if sf then
        self.ui.m_rankIcon:setSpriteFrame(sf)
    end
    if string.isNilOrEmpty(picName2) then
        self.ui.m_rankIcon2:setVisible(false)
    else            
        sf = CCLoadSprite:call("getSF",picName2..".png")
        if sf then
            self.ui.m_rankIcon2:setSpriteFrame(sf)
        end
    end

    --@desc:获取当前subLevel后nextLevel的信息 1 <= nextLevel <= 2
    local function getNextLevelInfo(level, subLevel, nextLevel)       
        local propInfo = self.controller:getXMLRankInfoByLevel(level, subLevel + nextLevel)
        --说明此处有晋升大段
        if not propInfo then
            local maxSubLv = self.controller:getCurMaxSubLevel(level)            
            level = level + 1
            subLevel = subLevel + nextLevel - maxSubLv       
            propInfo = self.controller:getXMLRankInfoByLevel(level,subLevel)      
        end
        return propInfo
    end

    --到达最大等级
    if self.controller:getUpgradeNeedScore() < 0 then
        -- self.ui.m_rankTipLbl:setString(text)
        local originStr = self.ui.m_rankLbl:getString()
        local maxStr = string.join("", originStr, getLang("169814"))
        self.ui.m_rankLbl:setString(maxStr)
    else
        local level = self.controller:getRankLevel()
        local prop1 = getNextLevelInfo(level,subLv,1)
        local prop2 = getNextLevelInfo(level,subLv,2)
        local p1 = self.controller:getUpgradeNeedScore()
        local p2 = getLang(prop1.name or "").."+"..prop1.knight_sub_level
        
        if prop1 and prop2 then
            --682160=下次考核中，荣誉积分达{0}，可升级至{1}\n积分达{2}可升级至{3}
            local p3 = self.controller:getUpgradeTwoLevelNeedScore()
            local p4 = getLang(prop2.name or "").."+"..prop2.knight_sub_level
            self.ui.m_rankTipLbl:setString(getLang("682160",p1,p2,p3,p4))
        else
            --682164=下次考核中，荣誉积分达{0}，可升级至{1}
            self.ui.m_rankTipLbl:setString(getLang("682164", p1, p2))
        end
    end
end

function KnightActLevelView:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function KnightActLevelView:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightActLevelView:update(t)
    
end

function KnightActLevelView:onClickHonourBtn( )
    local level = self.controller:getRankLevel()
    if self.controller:getRankLevel() <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("682146"))--682146=完成定级后，解锁授勋仪式
        return
    else
        local view = Drequire("game.knightActivity.knightLevel.KnightActHonourView").new()
        if view then
            PopupViewController:addPopupInView(view)
        end
    end
end

function KnightActLevelView:onClickStoreBtn( )
    self.controller:openStoreView()
end

function KnightActLevelView:onClickHistoryBtn( )
    --TODO
end

function KnightActLevelView:checkHasShowHonourView( )
    local uid = PlayerInfoController:getUid()
    local key = uid.."_KnightAct_Honnur"
    local _value = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
    --只有0升级到1才有
    if _value ~= 1 and self.controller:getRankLevel() == 1 then      
        local view = Drequire("game.knightActivity.knightLevel.KnightActHonourView").new()
        if view then
            PopupViewController:addPopupInView(view)
            return true
        end
    end
    return false
end

function KnightActLevelView:checkHasShowLvUpView( )
    local uid = PlayerInfoController:getUid()
    local key = uid.."_KnightAct_LevelUp"
    local _value = cc.UserDefault:getInstance():getIntegerForKey(key, 1)
    local level = self.controller:getRankLevel() * 1000 + self.controller:getRankSubLevel()
    if level > _value then        
        local view = Drequire("game.knightActivity.knightLevel.KnightActHonourUpLvView").new()
        if view then
            PopupViewController:addPopupInView(view)
            return true
        end
    end
    return false
end

function KnightActLevelView:addSpineAndParticle( ) 
    self.ui.m_spineNode:removeAllChildren()
    self.ui.m_particleNode:removeAllChildren()
    local parName
    local animationName = "rank_"..self.controller:getRankLevel().."_sg"
    if self.controller:getRankLevel() <= 5  then
        parName = {"knight_liangdian1.plist","knight_liangdian1.plist","knight_shine_1.plist"}
    else
        parName = {"knight_liangdian2.plist","knight_liangdian2.plist","knight_shine_2.plist"}
    end
    --plist
    local params = {}
    params.parNode = self.ui.m_particleNode    
    params.tblParticles = parName
    params.tblPositions = {ccp(-200,0),ccp(200,-10),ccp(0,0)}   
    createParticlesNode(params)
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_KnightRankLight.atlas" 
    local skin_json = rootPath .. "sk_KnightRankLight.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local cktx = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if cktx then
        	cktx:setToSetupPose()
            cktx:setAnimation(0, animationName, true)            
            self.ui.m_spineNode:addChild(cktx)
        end
    end
end
----------------------AchievementPageCell-------------------------
function AchievementPageCell:ctor(info,listSize)
    self.cellSize = listSize
    self:setData(info)   
end

function AchievementPageCell:setData(info)
    local itemNode = CCNode:create()
    itemNode:setTag(1)
    self:removeChildByTag(1)
    self:addChild(itemNode)

    local offset_x = 140
    local startX = 65
    for idx,v in ipairs(info or {}) do
        local node = achievementItem.new(v)
        local pos_x,pos_y
        if idx <= 4 then
            pos_x = startX + (idx-1) * offset_x
            pos_y = 290
        else
            pos_x = startX + (idx-5) * offset_x
            pos_y = 110
        end
        node:setPosition(ccp(pos_x,pos_y))
        itemNode:addChild(node)
	end
end

----------------------AchievementPageCell-------------------------
return KnightActLevelView
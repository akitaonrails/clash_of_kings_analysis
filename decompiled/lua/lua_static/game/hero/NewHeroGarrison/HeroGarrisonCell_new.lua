local HeroManager = require("game.hero.HeroManager")
local pregressWidth = 540
local iconWidth = 130
local civilIconWidth = 80
local cellTitlePosY = 410
local headListPosY = 287
local m_listBgSpritePosY = 155
local buffListNodePoY = 134
local buffTableViewPosY = 50
local buffTableWidth = 574
-------------------------------------------- HeroGarrisonCell_new Start --------------------------------------------
local HeroGarrisonCell_new = class("HeroGarrisonCell_new", function()
    return cc.Layer:create()
end)

function HeroGarrisonCell_new:create(idx)
    local ret = HeroGarrisonCell_new.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonCell_new_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function HeroGarrisonCell_new:initView(idx )
    self.m_isTouchedCell = 0
    self.m_isTouchedMore = 1
    self.m_nowSelectedHeroId = ""
    self.m_nowChangedHeroId = ""
    self.ui.m_Node2:setPositionY(0)
    self.ui.m_Node1:setVisible(false)
    self.ui.m_buffListTableView:setTouchEnabled(false)
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
    self.ui.m_clickBtn_More:setSwallowsTouches(false)
    self.ui.m_clickBtn_serial:setSwallowsTouches(false)
    self.isGuide = false
    return true
end

function HeroGarrisonCell_new:refreshCell(info , idx)
    -- MyPrint('HeroGarrisonCell_new:refreshCell ' .. idx)
    self.m_data = info
    if self.m_data and self.m_data.id then
        --title
        local islocked = false
        local titleUnlockDialog = ""
        if self.m_data.unlock then -- "unlock"  = "1;10|2;15"
            local titleUnlockTbl = string.split(self.m_data.unlock , "|")
            if titleUnlockTbl and #titleUnlockTbl > 0 then
                for k,v in pairs(titleUnlockTbl) do -- 1;10
                    local titleUnlockTbl1 = string.split(v , ";")
                    if titleUnlockTbl1 and #titleUnlockTbl1 > 0 and titleUnlockTbl1[1] and titleUnlockTbl1[2] then
                        if tonumber(titleUnlockTbl1[1]) == 0 then
                            break
                        elseif tonumber(titleUnlockTbl1[1]) == 1 then
                            local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
                            mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
                            if mainCityLv < tonumber(titleUnlockTbl1[2]) then
                                islocked = true
                                titleUnlockDialog = getLang("169900" , titleUnlockTbl1[2])
                                break
                            end
                        elseif tonumber(titleUnlockTbl1[1]) == 2 then
                            local curPrestige = CivilizationController:getCivilizationPrestige()
                            local curCivType = CivilizationController:getCivilizationType()
                            if curCivType ~= 0 and curCivType > 0 then
                                local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
                                if level < tonumber(titleUnlockTbl1[2]) then
                                    islocked = true
                                    titleUnlockDialog = getLang("169901" , titleUnlockTbl1[2])
                                    break
                                end
                            end
                        elseif tonumber(titleUnlockTbl1[1]) == 3 then
                            local playerInfo = globalData:getProperty("playerInfo")
                            local level = playerInfo:getProperty("level")
                            if level < tonumber(titleUnlockTbl1[2]) then
                                islocked = true
                                titleUnlockDialog = getLang("169902" , titleUnlockTbl1[2])
                                break
                            end
                        end
                    end
                end
            end
        end
        self.ui.m_unlockNumLabel:setString(HeroManager:getOfficeOccupyNumByOfficeId(self.m_data.id).."/"..HeroManager:getOfficeNumByOfficeId(self.m_data.id))
        self.ui.m_numSpr:setPositionX(self.ui.m_unlockNumLabel:getPositionX() - self.ui.m_unlockNumLabel:getContentSize().width)
        if islocked and self.m_data.name then
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.spr_titleBg, true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_arrowSprite, true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_numSpr, true)
            self.ui.m_desLabel:setString(getLang(self.m_data.name) .. "(" ..titleUnlockDialog .. ")")
            self.ui.m_desLabel:setColor(cc.c3b(125, 125, 125))
            self.ui.m_unlockNumLabel:setColor(cc.c3b(125, 125, 125))
            self.ui.m_clickBtn_serial:setEnabled(false)
        else
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_iconSprite, false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.spr_titleBg, false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_arrowSprite, false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_numSpr, false)
            self.ui.m_desLabel:setString(getLang(self.m_data.name))
            self.ui.m_desLabel:setColor(cc.c3b(195, 160, 124))
            self.ui.m_unlockNumLabel:setColor(cc.c3b(195, 160, 124))
            self.ui.m_clickBtn_serial:setEnabled(true)
        end
        self.m_id = tonumber(self.m_data.id)
        if self.m_data.isTouchedMore then
            self.m_isTouchedMore = tonumber(self.m_data.isTouchedMore)
        end
        if self.m_data.isTouchedCell then
            self.m_isTouchedCell = tonumber(self.m_data.isTouchedCell)
        end
        self:setIsTouched()

        local officeNum = HeroManager:getOfficeNumByOfficeId(self.m_data.id)
        local tmpCnt = 0
        local tmpSubTypes = {}
        local bOpen = CCCommonUtilsForLua:isFunOpenByKey("new_general_office")
        if self.m_data.subType then -- subType是后加的配置，可能没有，默认0全部显示
            tmpSubTypes = string.split(self.m_data.subType, '|')
        end
        for i=1,officeNum do
            local bCreate = true
            if bOpen==false and tmpSubTypes[i] and tmpSubTypes[i] ~="0" then
                bCreate = false
            end
            if bCreate then
                tmpCnt = tmpCnt+1
            end
        end
        self.ui.m_unlockNumLabel:setString(HeroManager:getOfficeOccupyNumByOfficeId(self.m_data.id).."/"..tostring(tmpCnt))

        self:refreshRedPoint(islocked)
        if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
            self.ui.m_numSpr:setVisible(false)
        end

        if self.m_isTouchedCell == 0 then
            --smallHeroIcon
            if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
                self.ui.m_smallHeroNode:setVisible(true)
                local tempPosX = self.ui.m_unlockNumLabel:getPositionX() - self.ui.m_unlockNumLabel:getContentSize().width - 35
                self.ui.m_smallHeroNode:setPositionX(tempPosX)
                self.ui.m_smallHeroNode:removeAllChildren()

                local posX = 0
                for i = #self.m_data.heroOrderList, 1, -1 do
                    local heroId = self.m_data.heroOrderList[i]
                    if heroId ~="" then
                        local rootNode = CCNode:create()
                        rootNode:setPositionX(posX)
                        rootNode:setScale(0.4)
                        self.ui.m_smallHeroNode:addChild(rootNode)

                        -- local bgSpr = CCLoadSprite:call("createSprite","KIng_frame_02.png")
                        -- rootNode:addChild(bgSpr)
                        local heroIcon = HeroManager.createHeroHead(heroId)
                        if heroIcon then
                            heroIcon:setAnchorPoint(cc.p(0.5, 0.5))
                            rootNode:addChild(heroIcon)
                            CCCommonUtilsForLua:call("setSpriteMaxSize", heroIcon, 120, true)
                        end

                        posX = posX - 55
                    end
                end
            end
            
            return
        end

        self.ui.m_smallHeroNode:setVisible(false)

        --head
        self.ui.m_headListNode:removeAllChildren()
        local viewSize = self.ui.m_headListNode:getContentSize()
        local cellWidth = 160
        local cellDeltaWidth = 30
        local isShowAll = 0
        local nowPosX = cellWidth * 0.5
        local posY = viewSize.height * 0.5
        -- if officeNum == 1 then
        --     nowPosX = 0
        -- elseif officeNum == 2 then
        --     nowPosX = - (cellDeltaWidth + cellWidth) / 2
        -- elseif officeNum == 3 then
        --     nowPosX = - (cellDeltaWidth + cellWidth)
        -- end

        local scrollView = cc.ScrollView:create()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(kCCScrollViewDirectionHorizontal)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        -- scrollView:setPosition(cc.p(50, 130))
        scrollView:setContentSize(cc.size((cellWidth + cellDeltaWidth) * officeNum, viewSize.height))
        self.ui.m_headListNode:addChild(scrollView)
        self.m_scrollView = scrollView
        self.headList = {}
        for i=1,officeNum do
            local bCreate = true
            if bOpen==false and tmpSubTypes[i] and tmpSubTypes[i] ~="0" then
                bCreate = false
            end
            if bCreate then
                local heroCell = Drequire("game.hero.NewHeroGarrison.HeroGarrisonHeadCell"):create(self.m_data , isShowAll , i , 1)
                heroCell:setPosition(nowPosX, posY)
                self.m_scrollView:addChild(heroCell)
                nowPosX = nowPosX + (cellDeltaWidth + cellWidth)
                table.insert(self.headList, heroCell)
            end
        end
        --buff
        self.ui.m_desLabel1:setString(getLang("169906"))
        self.ui.m_desLabel2:setString(getLang("169905"))
        self.ui.m_desLabel3:setString(getLang("169904"))
        local labelData = HeroManager:getLabelData(1, self.m_data.id )
        -- dump(self.m_data, 'hero--------')
        for k,v in pairs(labelData) do
            v.isShowOrigin = 1
            v.selecedHeroId = ""
            v.changedHeroId = ""
            v.selecedId = 1
        end
        self.ui:setTableViewDataSource("m_buffListTableView" , labelData)
    end
end

function HeroGarrisonCell_new:onClickCellMore(  )
    if self.m_isTouchedMore == 1 then
        self.m_isTouchedMore = 0 
    else 
        self.m_isTouchedMore = 1 
    end
    if self.m_id then
        local pobj = CCDictionary:create()
        pobj:setObject(CCInteger:create(self.m_id), "id")
        pobj:setObject(CCInteger:create(self.m_isTouchedMore), "isTouchedMore") -- 是否点击了三角展开
        CCSafeNotificationCenter:postNotification("heroGarrison_Cell_Touched",pobj)
    end
end
function HeroGarrisonCell_new:onClickCellTitle(  )
    if self.m_isTouchedCell == 1 then
        self.m_isTouchedCell = 0 
        self.m_isTouchedMore = 1
    else 
        self.m_isTouchedCell = 1 
    end
    if self.m_id then
        local pobj = CCDictionary:create()
        pobj:setObject(CCInteger:create(self.m_id), "id")
        pobj:setObject(CCInteger:create(self.m_isTouchedCell), "isTouchedCell") -- 是否点击了三角展开
        CCSafeNotificationCenter:postNotification("heroGarrison_Cell_Touched",pobj)
    end
end

function HeroGarrisonCell_new:setIsTouched( )
    self.ui.m_arrSprite:setRotation(0)
    if self.m_isTouchedCell == 1 then
        self.ui.m_Node1:setVisible(true)
        self.ui.m_Node1:setPositionX(0)
        local viewSize = cc.size(buffTableWidth ,53 )
        self.ui.m_arrowSprite:setRotation(90)
        if self.m_isTouchedMore == 1 then
            local addHeight = HeroManager:getLabelHeightByOfficeId( self.m_data)
            viewSize = cc.size(buffTableWidth ,53 + addHeight)
            self.ui.m_Node2:setPositionY(cellTitlePosY + addHeight)
            self.ui.m_headListNode:setPositionY(headListPosY + addHeight)
            self.ui.node_buffList:setPositionY(buffListNodePoY + addHeight)
            self.ui.m_arrSprite:setRotation(180)
        else
            self.ui.node_buffList:setPositionY(buffListNodePoY)
            self.ui.m_headListNode:setPositionY(headListPosY)
            self.ui.m_Node2:setPositionY(cellTitlePosY)
        end
        self.ui.m_buffListTableView:setContentSize(viewSize)
        self.ui.m_buffListTableView:setViewSize(viewSize)
    else
        self.ui.m_Node2:setPositionY(0)
        self.ui.m_Node1:setVisible(false)
        self.ui.m_Node1:setPositionX(-100000)
        self.ui.m_arrowSprite:setRotation(0)
    end
end

function HeroGarrisonCell_new:refreshRedPoint(islocked)
    local unlockPosNum = HeroManager:getOfficeUnlockPosNumByOfficeId(self.m_data.id)
    local occupyPosNum = HeroManager:getOfficeOccupyNumByOfficeId(self.m_data.id)
    self.ui.m_redPoint:setVisible(not islocked and occupyPosNum < unlockPosNum)
end

function HeroGarrisonCell_new:onEnter(  )
    
end

function HeroGarrisonCell_new:onExit(  )
    
end

-- 获取引导结点
function HeroGarrisonCell_new:getGuideNode(key)
    if key == "arrow" then
        return self.ui.m_arrowSprite
    elseif key == "head" then
        if self.headList then
            return self.headList[1]:getGuideNode()
        end
    end
end

function HeroGarrisonCell_new:setIsGuide(guide)
    self.isGuide = guide
end

function HeroGarrisonCell_new:doGuide()
    if self.headList then
        return self.headList[1]:postTouchEvent()
    end
end
-------------------------------------------- HeroGarrisonCell_new End --------------------------------------------

return HeroGarrisonCell_new

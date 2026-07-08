--@author: zhoupeng
--@date: 2017-11-8

local loprint = function(...)
    print(...)
end

local FUN_BUILD_QIJI = 422000055 -- 奇迹建筑


local bgColorH = {108, 190, 285, 24, 52}
local bgColorS = {0.7, 0.7, 1.0, 1.0, 1.0}
local bgColorB = {1.0, 1.0, 1.0, 1.0, 1.0}

--class
local FangJianBeiView = class("FangJianBeiView",
    function()
        return PopupBaseView:create()
    end
)

--fields
FangJianBeiView.m_page = 2 --int

--functions
function FangJianBeiView:create()
    local view = FangJianBeiView.new()
    Drequire("game.FangJianBei.FangJianBeiView_Lua_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function FangJianBeiView:initView() --int

    CCLoadSprite:call("doResourceByCommonIndex", 11, true)

    self:setContentSize(self.ui.nodeccb:getContentSize())
    -- self:changeBGHeight(self.m_buildBG)

    local extH = self:call("getExtendHeight")
    local extH = 0
    self.m_extH = extH

    self.ui.m_buildBG:getPositionY()

    self.ui.m_parNode:getPositionY()
    
    self.ui.m_infoNode:setContentSize(cc.size(self.ui.m_infoNode:getContentSize().width, self.ui.m_infoNode:getContentSize().height+extH))
    -- self.ui.m_infoNode:setPositionY(self.ui.m_infoNode:getPositionY()-extH)
    self.ui.m_parNode:setPositionY(self.ui.m_parNode:getPositionY()+extH/2)
    
    self.m_scrollView = cc.ScrollView:create(self.ui.m_infoNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL) --kCCScrollViewDirectionVertical
    self.m_scrollView:setPosition(cc.p(0,0))
    self.ui.m_infoNode:addChild(self.m_scrollView)

    
    self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY()-extH)
    
    self.m_curIdx = 4
    self.m_isInitEnd = false
    self.m_waitInterface = nil

    --时机系列
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --触控系列
    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            return self:onTouchEnded(x, y)
        end
    end

    self:registerScriptTouchHandler(onTouch)

    return true
end

function FangJianBeiView:onEnter()

    self.m_isInitEnd = false
    self:setTitleName(getLang("160582"))

    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)

    self:initData()
end

function FangJianBeiView:onExit()

    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", false)
end

function FangJianBeiView:initData()
    -- body
    local buildDict = CCCommonUtilsForLua:getGroupByKey("miracle_buff");
    local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_QIJI)
    local buildlevel = 0 -- 等级
    local starNum = 0 --  荣耀
    local buildIcon = ""
    if buildInfo then
        buildlevel = buildInfo:getProperty("level")
        starNum = buildInfo:getProperty("starNum")
        buildIcon = buildInfo:getProperty("pic")

        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            buildIcon = buildIcon..".png";
        else
            buildIcon = buildIcon.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png";
        end
    end

    -- buildlevel = buildlevel + starNum -- 最终建筑等级

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local nMiracleBuffLevel = playerInfo:getProperty("nMiracleBuffLevel")

    -- 测试数据
    -- local arr = {}
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,10|153;154;155;156,2|220;221;222;223,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")
    -- table.insert(arr,"50;51;52;53,2|154,2")

    -- dump(arr, "-----")

    self.m_curList = {}
    self.m_curItemIdx = 1
    for k,v in pairs(buildDict) do
        if v.type and v.type == "1" then -- type: 1 免费开启
            v.isOpen = (tonumber(v.level) <= buildlevel + starNum)
            v.isSelect = nMiracleBuffLevel == tonumber(v.order)
            v.buildlevel = buildlevel
            -- v.para = arr[tonumber(v.order)]
            v.buildIcon = buildIcon
            table.insert(self.m_curList,v)
        end
    end
    -- self.m_curList[1].para = arr[1]

    table.sort( self.m_curList, function ( a,b )
        -- body
        return a.order < b.order
    end )

    self:onShowData()
end


function FangJianBeiView:onShowData()
    self.ui.m_bgNode:removeAllChildren()
    
    local tbg = CCLoadSprite:call("loadResource","UI_UseSkill_picture_blackwhite.png") --Sprite
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture()) --SpriteBatchNode
    local maxHight = getWinSize().height; --int
    local curHight = -500; --int
    local rgbColor = CCCommonUtilsForLua:call("covertHSBToRGB", bgColorH[self.m_page], bgColorS[self.m_page], bgColorB[self.m_page])
    while (curHight < maxHight) do
        local bg = CCCommonUtilsForLua:call("addFilterSprite","UI_UseSkill_picture_blackwhite.png", rgbColor, 0, 1.04, 4.4); --Sprite
        bg:setAnchorPoint(cc.p(0, 1))
        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end

    self.ui.m_bgNode:addChild(tBatchNode)
    
    self.ui.m_parNode:removeAllChildren()
    for i = 1, 2, 1 do
        local particle = ParticleController:call("createParticle", "SkillBG_G_" .. i )

        if (self.m_page == 1) then
            particle:setStartColor(cc.c4f(0, 1, 0, 1))
        elseif (self.m_page == 2) then
            particle:setStartColor(cc.c4f(0, 0.5, 1, 1))
        elseif (self.m_page == 3) then
            particle:setStartColor(cc.c4f(1, 0, 1, 1))
        elseif (self.m_page == 4) then
            particle:setStartColor(cc.c4f(1, 0.4, 0, 1))
        elseif (self.m_page == 5) then
            particle:setStartColor(cc.c4f(1, 1, 0, 1))
        end

        particle:setPositionY(i==1 and -self.m_extH/2 or self.m_extH/2)
        self.ui.m_parNode:addChild(particle)
    end
    
    local infoSize = self.ui.m_infoNode:getContentSize()
    local cellW = 204
    -- local offX = 116
    -- local offY = 120
    local offX = 116
    local offY = 120
    local dataSize = #self.m_curList
    
    local sumH = cellW * (2 + (dataSize-2)/2 )
    if (dataSize%2==0) then
        sumH = sumH - cellW
    end
    sumH = offY + sumH + offY

    if sumH < infoSize.height then
        sumH = infoSize.height
    end
    
    local curY = sumH - offY
    self.m_scrollView:getContainer():removeAllChildren()

    --预知class，
    local FangJianBeiCell = Drequire("game.FangJianBei.FangJianBeiCell")
    
    --注意LUA I从1开始的
    local length = #self.m_curList
    
    for i = 0, length - 1, 1 do
        local cell = FangJianBeiCell:create(self.m_curList, i) --这里data是正确的，但是i是小1的index。
        if (i==0) then
            cell:setPosition(cc.p(offX+cellW, curY))
            curY = curY - cellW
        else
            local curX = offX
            if (i%4==0 or i%4==3) then
                curX = curX + cellW * 2
            end

            if (i%2==0) then
                curY = curY - cellW
            end

            cell:setPosition(cc.p(curX, curY))
        end
        self.m_scrollView:addChild(cell)
        self.m_curList[i + 1].cell = cell
    end

    self.m_scrollView:setContentSize(cc.size(infoSize.width, sumH))
    self.m_scrollView:setContentOffset(cc.p(0, infoSize.height - sumH))
    
end

function FangJianBeiView:onTouchBegan(x, y)
    return true
end

function FangJianBeiView:onTouchEnded(x, y)
    local arr = self.m_scrollView:getContainer():getChildren() --array table Vector<node*>
    --如果获得的arr的元素格式并不对，再单独存储。
    for k, v in ipairs(arr) do
        -- FangJianBeiCell* cell = dynamic_cast<FangJianBeiCell*>(arr.at(i))
        local cell = v
        if (cell) then
            local st = cell:cellTouchEnded(x, y)
            if (st) then

                self.m_curItemIdx = cell:getIdx()

                local FangJianBeiDetail = Drequire("game.FangJianBei.FangJianBeiDetail")
                local view = FangJianBeiDetail:create(self.m_curList[self.m_curItemIdx], function(pos, state)
                        self:onUpdateUI(pos, state)
                    end)
                -- self:addChild(view)
                PopupViewController:addPopupView(view)

                -- view:setPositionY(view:getPositionY() - self.m_extH /2)
                -- view:setPosition(self.ui.m_infoNode:getPosition())
                break
            end
        end
    end
end

function FangJianBeiView:onUpdateUI(pos, state)
    for k,v in ipairs(self.m_curList) do
        if v.order == pos then
            v.isSelect = state
        else
            v.isSelect = false
        end

        v.cell:onUpdateUI()
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if state then
        playerInfo:setProperty("nMiracleBuffLevel", pos)
    else
        playerInfo:setProperty("nMiracleBuffLevel", 0)
    end

    -- FangJianBeiEffectMgr.getInstance():setNeedUpdate()
    FangJianBeiEffectMgr.getInstance():updateEffect()

end

return FangJianBeiView
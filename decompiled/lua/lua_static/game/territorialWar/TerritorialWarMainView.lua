--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            首页视图                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarMainView = class( "TerritorialWarMainView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)

    local view = TerritorialWarMainView.new()
	Drequire("game.territorialWar.TerritorialWarMainView_ui"):create(view, 5)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             视图中静态部分，如标题等不受外界数据影响的放入此函数中                                    *
 *             非上面规则的界面操作，放入 updateUI                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initView()
    self.ctl = TerritorialWarController.getInstance()
    self.ui.m_titleTxt:setString( getLang("52525283") ) --52525283=领地之争
    self.ui.m_desLabel:setString( getLang("52525284") ) --52525284=攻占建筑，夺取晶矿！
    self.ui.m_r4SelectLabel:setString( getLang("52525286") ) --52525286=R4可报名
    self:initAnim()
    self:updateUI()
end

 --[[********************************************************************************************
 * initAnim -- 初始化背景spine动画，对背景图进行y轴缩放                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initAnim()
    local atlasfile = "sk_startmain.atlas"
    local jsonfile = "startmain.json"
    local effect = utils.createSpineAnimation(atlasfile, jsonfile)
    if effect then
        self.ui.m_animNode:addChild(effect,0)
        effect:setAnimation(0, "ani2_loop", true)
    end

    local size  = cc.Director:getInstance():getIFWinSize()
    local scale = (size.height - 80) / 1240
    self.ui.m_bgImg:setScaleY(scale)
end

 --[[********************************************************************************************
 * initStateLabel -- 初始化顶部阶段文本和阶段倒计时                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initStateLabel()
    local state = self.ctl:getMenuCurState()
    local str   = ""

    if state == 0 then 
        str = "52525479" --52525479=休息阶段
    end
    if state == 1 then 
        str = "52525480" --52525480=报名阶段
    end
    if state == 2 then 
        str = "52525481" --52525481=匹配阶段
    end
    if state == 3 then 
        str = "52525482" --52525482=战斗阶段
    end
    if state == 4 then 
        str = "52525483" --52525483=发奖阶段
    end

    self.ui.m_desLabel:setString( getLang(str) )

    self.stateEndtime = self.ctl:getCurStateEndTime()
    self.ui.m_timeLabel:setString( CC_SECTOA(self.stateEndtime))

    if self.stateEndtime > 0 then 
        if self.stateEntry then
            unscheduleLuaScriptFunc(self.stateEntry)
            self.stateEntry = nil
        end
        self.stateEntry = scheduleLuaScriptFunc(self, self.updateStateTime)
    end
end

 --[[********************************************************************************************
 * updateStateTime -- 更新顶部阶段倒计时时间文本                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:updateStateTime()
    self.stateEndtime = self.ctl:getCurStateEndTime()
    if self.stateEndtime < 0 then
        if self.stateEntry then
            unscheduleLuaScriptFunc(self.stateEntry)
            self.stateEntry = nil
            self.ctl.updateDataCallback = function()
                self:updateUI()
            end
            self.ctl:requestActivityDetail()
        end
        return
    end
    self.ui.m_timeLabel:setString( CC_SECTOA(self.stateEndtime))
end

 --[[********************************************************************************************
 * initOwnerAllianceInfo -- 初始化我方联盟信息                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initOwnerAllianceInfo()
    local model = self.ctl:getOwnerAllianceInfo()
    local Lside = model.side
    if Lside == nil or Lside == "0" then 
        Lside = "2"
    end

    self:initAllianceInfo(model, Lside)
end

 --[[********************************************************************************************
 * initEnemyAllianceInfo -- 初始化敌方联盟信息                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initEnemyAllianceInfo()
    local model = self.ctl:getEnemyAllianceInfo()
    local Lside = "1"
    if model.side == nil or Lside == "0" then 
        
    else
        Lside = model.side
        if Lside == nil then 
            Lside = "2"
        end
    end
    
    self:initAllianceInfo(model, Lside)
end

 --[[********************************************************************************************
 * initAllianceInfo -- 根据联盟信息，设置对应ui                                                    *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       Lside: 1红方，右侧  2蓝方，左侧                                                          *
 *       model: 联盟信息                                                                        *
 *              abbr        String 简称                                                         *
 *              sid         String 王国号                                                       *
 *              icon        String 联盟旗帜                                                     *
 *              power       long   战力                                                         *
 *              side        int    阵营                                                         *
 *              fightResult int    输赢 1 赢 2 输 0 初始                                         *
 *              mvp         object mvp 玩家信息                                                  *
 *                                                                                             *
 *              name     String 玩家名称                                                        *
 *              pic      String 头像相关                                                        *
 *              picVer   int    头像相关                                                        *
 *              picfraId String 头像相关                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initAllianceInfo(model, Lside)
    --联盟名称
    local name = getLang("52525484") --52525484=待定
    if model.sid ~= nil then 
        name = "#"..model.sid.." ["..model.abbr.."]"
    end

    --联盟战力
    local power = "???"
    if model.power ~= nil then 
        power = CC_ITOA_K(tonumber(model.power))
    end

    self.ui["m_ALiName_"    .. Lside]:setString( name )
    self.ui["m_powerValue_" .. Lside]:setString( power )
    self.ui["m_powerDes_"   .. Lside]:setString( getLang("52525485") ) --52525485=联盟战斗力
    self.ui["m_mvpNode_"    .. Lside]:setVisible( model.mvp ~= nil )
    self.ui["m_icon_"       .. Lside]:removeAllChildren()

    --设置联盟旗帜
    if model.icon == nil then 
        model.icon = ""
    end
    local flag = AllianceFlagPar:call("create", model.icon..".png")
    flag = tolua.cast(flag, "cc.Node")
	flag:setScale(140/flag:getContentSize().width)
    self.ui["m_icon_" .. Lside]:addChild( flag )

    --设置mvp玩家数据
    if model.mvp ~= nil then 
        self.ui["m_mvpDes_" .. Lside]:setString( getLang("52525486") ) --52525486=MVP
        self.ui["m_mvpName_" .. Lside]:setString( model.mvp.name )
        local info_pic = model.mvp.pic
        if info_pic ~= "" then 
            local pics = string.split(info_pic, ".png")
            if #pics == 1 then 
                info_pic = info_pic..".png"
            end
            local avatar = CCLoadSprite:call("createSprite", info_pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
            size = avatar:getSpriteFrame():getRect()
            scale = 50 / size.width
            avatar:setScale(scale)
            self.ui["m_mvpAvatar_" .. Lside]:removeAllChildren()
            self.ui["m_mvpAvatar_" .. Lside]:addChild(avatar)
        end
    end
    
    --胜利特效
    if model.fightResult == "1" then 
        self:addWinEffect(Lside)
    end

    --失败特效
    if model.fightResult == "2" then 
        self:addLoseEffect(Lside)
    end
end

 --[[********************************************************************************************
 * addWinEffect -- 添加胜利文本特效 spine动画                                                     *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       Lside: 1红方，右侧  2蓝方，左侧                                                          *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:addWinEffect(Lside)
    local atlasfile = "sk_startmainwin.atlas"
    local jsonfile = "win.json"
    local effect = utils.createSpineAnimation(atlasfile, jsonfile)
    if effect then
        self.ui.m_effectNode:addChild(effect)
        effect:setAnimation(0, "win", true)
        if Lside == "1" then 
            effect:setPosition(ccp(530,-500))
        else
            effect:setPosition(ccp(120,-500))
        end
    end
end

 --[[********************************************************************************************
 * addLoseEffect -- 添加失败文本特效 spine动画                                                     *
 *                                                                                             *
 * PARAM:                                                                                      *
 *       Lside: 1红方，右侧  2蓝方，左侧                                                          *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:addLoseEffect(Lside)
    local atlasfile = "sk_startmainlose.atlas"
    local jsonfile = "lose.json"
    local effect = utils.createSpineAnimation(atlasfile, jsonfile)
    if effect then
        self.ui.m_effectNode:addChild(effect)
        effect:setAnimation(0, "lose", true)
        if Lside == "1" then 
            effect:setPosition(ccp(530,-500))
        else
            effect:setPosition(ccp(120,-500))
        end
    end
end

 --[[********************************************************************************************
 * updateUI -- 更新试图                                                                          *
 *             受网络数据影响的界面刷新放入此函数中                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:updateUI()
    self.ui.m_r4Node:setVisible( self.ctl:IsAllianceManager() )
    self.ui.m_r4Flag:setVisible( self.ctl:getR4Flag() )
    self:initState()
    self:initStateLabel()
    self.ui.m_effectNode:removeAllChildren()
    self:initOwnerAllianceInfo()
    self:initEnemyAllianceInfo()
end

 --[[********************************************************************************************
 * updateLeftTime -- 更新页面中倒计时时间                                                          *
 *                   倒计时仅根据 self.leftTime 来进行定时刷新，无论 该字段值来源于何处                 *
 *=============================================================================================]]
function TerritorialWarMainView:updateLeftTime()
    if self.leftTime ~= nil and self.leftTime <= 0 and self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
        self.ctl.updateDataCallback = function()
            self:updateUI()
        end
        self.ctl:requestActivityDetail()
        return
    end
    self.ui.m_stateLabel:setString( getLang(self.leftTimeLang, CC_SECTOA(self.leftTime)) )
    self.ui.m_stateLabelbg:setVisible(true)
    self.leftTime = self.leftTime - 1
end

 --[[********************************************************************************************
 * startUpdateLeftTime -- 开始执行时间倒计时刷新                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:startUpdateLeftTime()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
    self.ui.m_stateLabel:setString( getLang(self.leftTimeLang, CC_SECTOA(self.leftTime)) ) 
    self.ui.m_stateLabelbg:setVisible(true)
end

 --[[********************************************************************************************
 * stopUpdateLeftTime -- 停止执行时间倒计时刷新                                                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:stopUpdateLeftTime()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

 --[[********************************************************************************************
 * initState -- 根据当前的状态改变ui显示和逻辑                                                       *
 * 
 * 各阶段按钮与提示文本状态
 *                        空闲        报名        匹配                战斗                      发奖
 *                                                        赛前        赛中      赛后
 * dialog 已报名联盟   xx后开始报名  xx后报名截止  对手匹配中 xx后开始比赛 比赛进行中  比赛已结束   比赛已结束
 * dialog 轮空联盟         /       xx后报名截止     /      本轮已轮空   本轮已轮空  本轮已轮空   本轮已轮空
 * dialog 未报名联盟       /       xx后报名截止     /          /          /          /          /
 * --------------——-----------------------------------------------------------------------------
 * button 已报名联盟    报名-灰     已报名-点    已报名-点  进入战场-灰  进入战场-点  本轮已结束-灰 本轮已结束
 * button 轮空联盟        /           /           /     进入战场-灰  进入战场-灰  进入战场-灰  本轮已结束
 * button 未报名联盟      /        报名-可点   未报名-置灰  未报名-灰   未报名-灰     未报名-灰   未报名-灰
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:initState()
    self.state = self.ctl:getMenuCurState()
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_btn, getLang("52525285") ) --52525285=报名

    --------------------------------- 空闲阶段 ---------------------------------
    if self.state == 0 then 
        self.leftTime     = self.ctl:getCurStateEndTime()
        self.leftTimeLang = "52525361" --52525361={0}后开始报名
        self:startUpdateLeftTime()
        
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525285")) --52525285=报名
        self.ui.m_btn:setEnabled(false)
        self.ui.m_r4Node:setVisible(true)
    end
    
    --------------------------------- 报名阶段 ---------------------------------
    if self.state == 1 then 
        self.ui.m_stateLabelbg:setVisible(true)
        self.leftTime     = self.ctl:getCurStateEndTime()
        self.leftTimeLang = "140163" --140163={0}后报名截止
        self:startUpdateLeftTime()
        self.ui.m_btn:setEnabled(true)
        if self.ctl:getSignUped() then 
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525354")) --52525354=已报名
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525285")) --52525285=报名
        end
    end
    
    --------------------------------- 匹配阶段 ---------------------------------
    if self.state == 2 then 
        self.ui.m_stateLabel:setString( "" )
        self.ui.m_stateLabelbg:setVisible(false)
        self.ui.m_btn:setEnabled(false)
        self.ui.m_r4Node:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525445")) --52525445=未报名
        
        if self.ctl:isSignUp() then
            self.ui.m_stateLabel:setString( getLang("52525363")) --52525363=匹配对手中
            self.ui.m_stateLabelbg:setVisible(true)
            self.ui.m_btn:setEnabled(true)
            self.ui.m_r4Node:setVisible(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525354")) --52525354=已报名
        end
    end
    
    --------------------------------- 战斗阶段 ---------------------------------
    if self.state == 3 then 
        if self.ctl:isSignUp() then
            --******************* 已报名 *******************
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525364")) --52525364=进入战场
            if isCrossServerNow() then 
                self.ui.m_btn:setEnabled(false)
            end
            self.ui.m_r4Node:setVisible(false)
            
            --******************* 轮空 *******************
            if self.ctl:isMiss() then
                self.ui.m_btn:setEnabled(false)
                self.ui.m_stateLabel:setString(getLang("52525426")) --52525426=本轮已轮空
                self.ui.m_stateLabelbg:setVisible(true)
            else
                --******************* 未轮空 *******************
                if self.ctl:canGotoBattleGround() then 
                    self.ui.m_btn:setEnabled(true)
                    self.ui.m_stateLabel:setString(getLang("52525345")) --52525345=比赛进行中
                    self.ui.m_stateLabelbg:setVisible(true)
                else
                    self.ui.m_btn:setEnabled(false)
                    self.leftTime = self.ctl.model.fightStartTime - getTimeStamp()
                    self.leftTimeLang = "52525344" --52525344={0}后比赛开始
                    self:startUpdateLeftTime()
                end
    
                if self.ctl:checkBattleOver() then 
                    self:stopUpdateLeftTime()
                    self.ui.m_stateLabel:setString(getLang("52525448")) --52525448=本轮已结束
                    self.ui.m_stateLabelbg:setVisible(true)
                    self.ui.m_btn:setEnabled(false)
                end
            end
        else
            --******************* 未报名 *******************
            self.ui.m_stateLabel:setString( "" )
            self.ui.m_stateLabelbg:setVisible(false)
            self.ui.m_btn:setEnabled(false)
            self.ui.m_r4Node:setVisible(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525445")) --52525445=未报名
        end
    end
    
    --------------------------------- 发奖阶段 ---------------------------------
    if self.state == 4 then 
        self.ui.m_btn:setEnabled(false)
        self.ui.m_r4Node:setVisible(false)
        self.ui.m_stateLabel:setString("")
        self.ui.m_stateLabelbg:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525445")) --52525445=未报名

        if self.ctl:isSignUp() then
            self.ui.m_stateLabel:setString(getLang("52525346")) --52525346=比赛已结束
            self.ui.m_stateLabelbg:setVisible(true)
            if self.ctl:isMiss() then
                self.ui.m_stateLabel:setString(getLang("52525426")) --52525426=本轮已轮空
                self.ui.m_stateLabelbg:setVisible(true)
            end
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525448")) --52525448=本轮已结束
        end
    end
end

 --[[********************************************************************************************
 * onButtonClick -- 视图中【报名按钮】点击相应函数                                                   *
 *                  在不同的状态中，所做操作不同                                                    *
 *                  空闲状态：无任何操作                                                           *
 *                  报名状态：弹出选择时间阶段面板                                                   *
 *                  匹配阶段：弹出选择时间阶段面板（此时面板只能看，不选改变）                            *
 *                  战斗阶段：调转到战场服                                                          *
 *                  发奖阶段：无任何操作                                                           *
 *                                                                                              *
 *=============================================================================================]]
function TerritorialWarMainView:onButtonClick()
    if self.state == 0 then --空闲状态，啥也不干
        return 
    end
    if self.state == 1 then --报名状态
        self:onSignUpButtonClick()
        return
    end
    if self.state == 2 then  -- 匹配
        self:onSignUpButtonClick()
        return
    end
    if self.state == 3 then -- 战斗
        self:gotoBattleGround()
        return
    end
    if self.state == 4 then -- 发奖，啥也不干
        return
    end
end

 --[[********************************************************************************************
 * gotoBattleGround -- 进入战场                                                                  *
 *                     此操作在条件允许情况下，会跨服到战场服                                         *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:gotoBattleGround()
    dump( self.waitEnter )
    if self.waitEnter then 
        return
    end
    self.ctl:enter()
end

 --[[********************************************************************************************
 * onSignUpButtonClick -- 打开时间阶段选择界面（报名界面）                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onSignUpButtonClick()
    self.ctl:requestActivityDetail()
    local view = Drequire("game.territorialWar.view.TerritorialWarSignUpView"):create(self.ctl:getSignUpData())
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * onRewardButtonClick -- 点击奖励面板                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onRewardButtonClick()
    local view = Drequire("game.territorialWar.view.TerritorialWarRewardView"):create(self.ctl:getRewardData())
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * onR4ChangeClick -- r4是否可报名多选框点击后响应函数                                               *
 *                    该操作不会直接操作数据和组件，直接发送请求，当请求回来后，刷新界面                   *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onR4ChangeClick()
    self.ctl:reqR4()
end

 --[[********************************************************************************************
 * refreshR4Data -- 刷新 r4是否可报名多选框 显示状态                                                 *
 *                  该函数为 MSG_TERRITORIALWAR_R4_CHANGE 消息回调                                 *
 *                  当r4改变请求发出，并收到消息后，响应此函数，对应 onR4ChangeClick 函数中发起请求       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:refreshR4Data()
    self.ui.m_r4Flag:setVisible(self.ctl:getR4Flag())
end

 --[[********************************************************************************************
 * updateSingUpStateData -- 更新报名信息                                                         *
 *                          该函数为 MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED 消息回调      *
 *                          当玩家改变了报名时间段后，会发送消息，并在网络消息回来后，回调该函数           *
 *                          改变了报名时间段 请求不在此视图操作                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:updateSingUpStateData()
    -- dump(self.ctl:getSignUped())
    if self.ctl:getSignUped() then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525354")) --52525354=已报名
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525285")) --52525285=报名
    end
end

 --[[********************************************************************************************
 * showWaitEnterbattleSceneLoading -- 显示跨服入场loading                                        *
 *                                    当玩家点击进入战场后，显示loading页面，并屏蔽当前页面所有操作     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:showWaitEnterbattleSceneLoading()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, "")
    self.ui.m_btn:setEnabled(false)
    local posx = self.ui.m_btn:getPositionX()    
    local posy = self.ui.m_btn:getPositionY()

    self.m_loadingIcon = CCLoadSprite:call("createSprite", "loading_1.png")
	self.m_loadingIcon:setAnchorPoint(ccp(0.5, 0.5))
    self.m_loadingIcon:setScale(0.6)
	self.m_loadingIcon:setPosition(ccp(posx, posy))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	self.m_loadingIcon:runAction(rotateForever)
	self:addChild(self.m_loadingIcon, 1000000)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return true
        elseif eventType == "moved" then  
            return true 
        else  
            return true 
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.waitEnter = true
end

 --[[********************************************************************************************
 * rmWaitEnterbattleSceneLoading -- 删除跨服入场loading                                          *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:rmWaitEnterbattleSceneLoading()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52525364")) --52525364=进入战场
    self.ui.m_btn:setEnabled(true)
    self.waitEnter = false
    self.ui.m_touchLayer:unregisterScriptTouchHandler()
    if self.m_loadingIcon then
		self.m_loadingIcon:removeFromParent()
		self.m_loadingIcon = nil
    end
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *            数据更新后，需要刷新视图，调用 updateUI 即可刷新                                        *
 *            通过对 TerritorialWarController 的 updateDataCallback 回调函数来进行监听              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onEnter()
    registerScriptObserver(self, self.refreshR4Data, "MSG_TERRITORIALWAR_R4_CHANGE")
    registerScriptObserver(self, self.updateSingUpStateData, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
    registerScriptObserver(self, self.showWaitEnterbattleSceneLoading, "MSG_TERRITORIALWAR_WAIT_ENTER_BATTLE_SCENE")
    registerScriptObserver(self, self.rmWaitEnterbattleSceneLoading, "MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")

    self.ctl.updateDataCallback = function()
        if self ~= nil and self.updateUI ~= nil then 
            self:updateUI()
        end
    end
    self.ctl:requestActivityDetail()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onExit()
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_R4_CHANGE")
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGEED")
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_WAIT_ENTER_BATTLE_SCENE")
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_RM_WAIT_ENTER_BATTLE_SCENE")
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    if self.stateEntry then
        unscheduleLuaScriptFunc(self.stateEntry)
        self.stateEntry = nil
    end
end

 --[[********************************************************************************************
 * onHelpClick -- 打开帮助面板                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onHelpClick()
    local params = {}
    params.title = getLang("138056")
    params.info = getLang("52525444")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

 --[[********************************************************************************************
 * onHelpButtonClick -- 右上角 帮助按钮 点击响应函数                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onHelpButtonClick( )
    self:onHelpClick()
    -- FaqHelper:call("getInstance"):call("showSingleFAQ", "45226")
end

 --[[********************************************************************************************
 * onReturnButtonClick -- 左上角 返回按钮 点击响应函数                                              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarMainView:onReturnButtonClick( )
	PopupViewController:call("goBackPopupView")
end

return TerritorialWarMainView
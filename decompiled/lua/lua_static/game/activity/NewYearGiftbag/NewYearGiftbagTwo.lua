-- @Author: cjh
-- @Desc:   策划送礼
-- @Note:   None

local NewYearGiftbagTwo = class("NewYearGiftbagTwo", function( )
    return PopupBaseView:create()
 end)




function NewYearGiftbagTwo:ctor()
   
end

function NewYearGiftbagTwo:create(param)

    local view = NewYearGiftbagTwo.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewYearGiftbagTwo.ccbi",1,viewSize,true,{'onClickGo','onBtnGoClk'})
    if view:initView(param) then 
        return view
    end 
end 
function NewYearGiftbagTwo:onEnter(  )

    -- self.ui.m_titleTxt:setString(getLang("9900289"))
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCall, getLang("5602028"))
    if self.checkUseNewCfg then
        self.ui.m_skyNode:setVisible(true)
        self.ui.m_subNode:setVisible(false)
    end
end

function NewYearGiftbagTwo:initView(param)
    self.para2_key = param
    self.m_ctrl = require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance()
    self.checkUseNewCfg = true
    local ret = self.m_ctrl:checkUseNewCfg()
    if ret and tonumber(ret) == 1 then
        self.checkUseNewCfg = true
    end
    gNotifierCenter:listen(self.m_ctrl.plannerbless_step, self.refreshStep, self)

    if self.checkUseNewCfg then
        self.ui.m_title:setString(getLang(self.m_ctrl.group_para3[1]))
        self.ui.m_descTxt:setString(getLang(self.m_ctrl.group_para2[self.para2_key][1]))
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_GoBtn"], getLang(101313))
    else
        self.ui.m_nameText:setString(getLang(self.m_ctrl.group_para3[1]))
        self.ui.m_contentTxt:setString(getLang(self.m_ctrl.group_para2[self.para2_key][1]))
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnGo"], getLang(101313))
    end

    -- if self.m_ctrl:getPresentStep() then
    --     self.m_ctrl:reqPresentStep("1",param)
    -- end
    -- utils.requestServer("worshipGodOfWealth.data", nil, nil, function ( tbl )
    --     local tbl = dictToLuaTable(tbl)
    --     print("aa")
    -- end )
    -- self.ui.m_btnCall:setEnabled(false)

    -- --道具背景框
    -- local bg = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
    -- CCCommonUtilsForLua:setSpriteMaxSize(bg, 78, true)
    -- self.ui.m_resNode:addChild(bg)

    -- local itemid
    -- self.param = param
    -- self.ui.m_titleText:setString("运营策划")
    -- if param == 1 then
    --     self.ui.m_tipTxt:setString("叮铃，本次维护完毕\n\n尊敬的领主大人\n\n请查收您本次的维护补偿。")
    --     itemid = "212069"
    --     -- itemid = "45048413"
    -- else
    --     self.ui.m_tipTxt:setString(" 这位同学，不要这样\n\n这次维护只要你下线，就可以领导补偿哦\n\n什么？不信？那我先发给您")
    --     itemid = "200334"
    -- end
    local widthAll = 0
    local resNode = nil
    if self.checkUseNewCfg then
        resNode = self.ui.m_resSkyNode
    else
        resNode = self.ui.m_resNode
    end
    resNode:removeAllChildren()
    XEvtTimer:getRewardById(self.m_ctrl.group_para2[self.para2_key][2], function (rwdData, rewardId)
        -- 要求显示多个奖励
        for index,data in ipairs(rwdData) do
            local iconNode = CCNode:create()
            LibaoCommonFunc.createRewardItemInfo(data, iconNode, 78, nil, nil, nil, true)-- 会清除iconNode上所有节点

            local bg = CCLoadSprite:createSprite("icon_kuang.png")
            bg:setAnchorPoint(ccp(0.5,0.5))
            bg:setScale(0.8)
            iconNode:addChild(bg)
            bg:setZOrder(-1)

            local width = iconNode:getContentSize().width
            local pos  = (index -1 )*(width + 98)
            iconNode:setPositionX(pos)
            resNode:addChild(iconNode)
            widthAll = pos
        end
        resNode:setPositionX(-widthAll/2)
        -- if self.checkUseNewCfg then
        --     LibaoCommonFunc.createRewardItemInfo(data, self.ui.m_resSkyNode, 78, nil, nil, nil, true)
        -- else
        --     LibaoCommonFunc.createRewardItemInfo(data, self.ui.m_resNode, 78, nil, nil, nil, true)
        -- end
    end)
    self:updateTalker()
    return true 
    -- local cmd = 'plannerbless.step'
	-- local params = {{"step",CCInteger:create("1")},{"value",CCString:create("360331")}}
	-- utils.requestServer( cmd, params, nil, function ( tbl )
	-- 	self:parsePresentStep(tbl)
	-- end )
end

function NewYearGiftbagTwo:updateTalker()
    if self.checkUseNewCfg then
        local talker = self.m_ctrl:getCurDayTalker()
        if talker and not string.isNilOrEmpty(talker) then
            local sf = CCLoadSprite:call("getSF", talker..".png")
            if sf then
                self.ui.m_talker:setSpriteFrame(sf)
            end
        end
    end
end

function NewYearGiftbagTwo:onBtnGoClk()
    self:onClickGo()
end

function NewYearGiftbagTwo:onClickGo()
    print("onClickGoBag")
    local ccud = cc.UserDefault:getInstance()
    local key = "GodSeatStep_"..PlayerInfoController:getUid()
    ccud:setIntegerForKey(key, 2)
    -- local cmd = 'plannerbless.step'
	-- local params = {{"step",CCInteger:create("2")},{"value",CCString:create("360332")}}
	-- utils.requestServer( cmd, params, nil, function ( tbl )
	-- 	self:parsePresentStep(tbl)
	-- end )

    if self.m_ctrl:getPresentStep() then
        self.m_ctrl:reqPresentStep("2", self.m_ctrl.group_para2[self.para2_key][1])
    end

    
end

function NewYearGiftbagTwo:refreshStep(rewards)
    self:dealReward(rewards)

    -- local NewYearGiftbagThree = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagThree")
    -- local view = NewYearGiftbagThree:create()
    -- if view then
    --     PopupViewController:addPopupView(view)
    -- end

    self:call("closeSelf")
end

function NewYearGiftbagTwo:onCleanup()
	gNotifierCenter:ignoreScope(self)
end

function NewYearGiftbagTwo:dealReward(rewards)
    if not table.isNilOrEmpty(rewards) then
        createTableFlyReward(rewards)
    end
end

return NewYearGiftbagTwo

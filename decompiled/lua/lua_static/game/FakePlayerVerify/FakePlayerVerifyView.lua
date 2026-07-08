-- @Author:fenghaibin 
-- @Date: 2022-02-18
-- @Description: 玩家验证view

local FakePlayerVerifyView = class("FakePlayerVerifyView", cc.Layer)
-- CIRCLE(0),//圆
-- RECTANGLE(1),//矩形
-- TRIANGLE(2),//三角形
-- SEMICIRCLE(3);//半圆
local Verify_Type = { 'circle', 'rectangle', 'triangle', 'semicircle'}
local NODE_NUM = 4
function FakePlayerVerifyView:ctor(params)
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/FakePlayerVerify_face.plist')
    utils.getExtendClass( "Template_ui" ):create(self,"FakePlayerVerifyView.ccbi",0,nil,true,
    {'onClickCehckBox1','onClickCehckBox2','onClickCehckBox3','onClickCehckBox4','onClickConfirm'})
	self:initView(params)
end

function FakePlayerVerifyView:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang('101274'))
    self.ui.m_desTxt:setString(getLang('360098'))
    self.ui.m_btnConfirm:setEnabled(false)
    local checkBoxTbl = { }
    for i = 1,NODE_NUM do
        local tmpNode = {
            self.ui['m_optionNode'..i],
            self.ui['m_checkBox'..i],
            self.ui['m_optionTxt'..i],
        }
        local txtNodeName = 'm_optionTxt' .. i
        table.insert(checkBoxTbl, tmpNode)
    end
    self.m_checkBoxTbl = checkBoxTbl
    self:setSelcetIdx()
    self.m_optNum = #checkBoxTbl
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():getEvent('onAnswerBack'):add(self.onAnswerBack,self)
    if table.isNilOrEmpty(params) then
        self:getMgrIns():reqRefreshData()
    else
        self:refreshView(params)
    end

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
end

function FakePlayerVerifyView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.FakePlayerVerify.FakePlayerVerifyMgr").getInstance()
    end
    return self.m_mgrIns
end

function FakePlayerVerifyView:refreshView(data)
    if table.isNilOrEmpty(data) then
        return
    end
    if not string.isNilOrEmpty(data.during) then
        self:runAction(utils.getDelayAction( tonumber(data.during), function (  )
            self:closeSelf()
        end ))
    end
    local spr = cc.Sprite:createWithBase64String(data.imageData)
    if spr then
        self.ui.m_sprRoot:addChild(spr)
    end
end

function FakePlayerVerifyView:closeSelf()
    self:removeFromParent()
end

function FakePlayerVerifyView:setSelcetIdx(opt_idx)
    for k,v in ipairs(self.m_checkBoxTbl) do
        if self.m_optNum and k <= self.m_optNum and opt_idx then
            if not self.m_opt_idx then
                self.ui.m_btnConfirm:setEnabled(true)
            end
            self.m_opt_idx = opt_idx
            v[2]:setVisible(k == opt_idx)
        else
            v[2]:setVisible(false)
        end
    end
end

function FakePlayerVerifyView:onClickCehckBox1()
    self:setSelcetIdx(1)
end

function FakePlayerVerifyView:onClickCehckBox2()
    self:setSelcetIdx(2)
end

function FakePlayerVerifyView:onClickCehckBox3()
    self:setSelcetIdx(3)
end

function FakePlayerVerifyView:onClickCehckBox4()
    self:setSelcetIdx(4)
end

function FakePlayerVerifyView:onClickConfirm()
    self:getMgrIns():reqAnswerReward(self.m_opt_idx-1)
    self:closeSelf()
end

function FakePlayerVerifyView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('onAnswerBack'):remove(self.onAnswerBack,self)
end

function FakePlayerVerifyView:onAnswerBack(answer_data)
    if table.isNilOrEmpty(answer_data) then
        return
    end
    -- self:closeSelf()
end

function FakePlayerVerifyView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function FakePlayerVerifyView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

function FakePlayerVerifyView:onTouchBegan(x, y)
    return true
end

function FakePlayerVerifyView:onTouchMoved(x, y)
end

function FakePlayerVerifyView:onTouchEnded(x, y)
end

return FakePlayerVerifyView
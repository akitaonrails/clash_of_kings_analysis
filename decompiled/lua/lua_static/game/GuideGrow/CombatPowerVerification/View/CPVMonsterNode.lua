---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 怪物节点
---------------------------------------------------------------------------------------------
local CPVMonsterNode = class("CPVMonsterNode", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CPVMonsterNode:ctor(config_id, canShowBtn)
	utils.getExtendClass( "Template_ui" ):create(self,"CPVMonsterNode.ccbi",0,nil,true,{
        'onBtnReset','onBtnMarch'
    })
    self:init(config_id, canShowBtn)
end
---------------------------------------------------------------------------------------------
-- init -- 初始化
---------------------------------------------------------------------------------------------
function CPVMonsterNode:init(config_id, canShowBtn)
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.command = self.mgrIns:getCommand()
    self.query = self.mgrIns:getQuery()
    LuaScriptGuideController:getInstance():addUI("CPVMain_INF_2", self.ui.m_resetBtn)
    if canShowBtn then
        local touchLayer = cc.Layer:create()
        self:addChild(touchLayer)
        local function touchHandle( eventType, x, y )
            if eventType == "began" then
                return self:onTouchBegan(x, y)
            elseif eventType == "moved" then
                return self:onTouchMoved(x, y)
            else
                self:onTouchEnded(x, y)
            end
        end
        touchLayer:registerScriptTouchHandler(touchHandle)
        touchLayer:setTouchEnabled(true)
        touchLayer:setSwallowsTouches(false)
    end
    self.ui.m_nameText2:setString(getLang('260029'))
    self.ui.m_nameText3:setString(getLang('41576039'))
    self.ui.m_btnNode:setVisible(false)
    local baseConfig = self.query:getMonsterModelData(config_id)
    local aniNode = self.query:getPetAnimation(baseConfig)
    self.ui.m_animRoot:addChild(aniNode)
    self.m_aniNode = aniNode
end
---------------------------------------------------------------------------------------------
-- refreshNode -- 刷新数据
---------------------------------------------------------------------------------------------
function CPVMonsterNode:refreshNode()
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function CPVMonsterNode:onTouchBegan(x, y)
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function CPVMonsterNode:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function CPVMonsterNode:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchNode, x, y) then
        self.ui.m_btnNode:setVisible(true)
    else
        self.ui.m_btnNode:setVisible(false)
    end
end
---------------------------------------------------------------------------------------------
-- onBtnReset -- 点击怪物设置
---------------------------------------------------------------------------------------------
function CPVMonsterNode:onBtnReset(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
    local view = Drequire('game.GuideGrow.CombatPowerVerification.View.CPVMonsterResetView'):create()
    PopupViewController:addPopupView(view)
    self.ui.m_btnNode:setVisible(false)
end
---------------------------------------------------------------------------------------------
-- onBtnMarch -- 点击行军
---------------------------------------------------------------------------------------------
function CPVMonsterNode:onBtnMarch()
    gNotifierCenter:trigger(Events.OnCPVMarchBegin)
    self.ui.m_btnNode:setVisible(false)
end
return CPVMonsterNode

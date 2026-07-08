-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能分解结果页面

local DragonSkillResolveShow = class("DragonSkillResolveShow", PopupBaseView)
function DragonSkillResolveShow:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillResolveShow.ccbi",0,nil,true,
    {'onComfrimBtn'})
    self:registerTouchFuncs()
	self:initView(data)
end

function DragonSkillResolveShow:initView(data)
    local params = {
        type = 0,
        itemId = data.itemId,
        num = data.num,
    }
    LibaoCommonFunc.createItemInfoShow(params, self.ui.m_itemNode, 70, nil, nil, true)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_comfirmBtn, getLang('confirm'))
    self.ui.m_itemName:setString(getLang('52512357', data.num))

    if data.itemName then
        self.ui.m_itemName:setString(data.itemName)
    end

    if data.btnTitle then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_comfirmBtn, data.btnTitle)
    end

    if data.callBack then
       self.callBack = data.callBack
    end
end

function DragonSkillResolveShow:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function DragonSkillResolveShow:onTouchMoved(x, y)
end

function DragonSkillResolveShow:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function DragonSkillResolveShow:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonSkillResolveShow:onComfrimBtn()
    if self.callBack then
        self.callBack()
    end
    self:closeSelf()
end

return DragonSkillResolveShow
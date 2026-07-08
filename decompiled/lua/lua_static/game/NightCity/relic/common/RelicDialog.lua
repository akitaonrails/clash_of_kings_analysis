-- @Author: yanwei
-- @Date: 2022-05-10 17:28:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-05-10 17:28:51
-- 提示弹窗
local RelicDialog = class('RelicDialog', PopupBaseView)

function RelicDialog:create(params)
    local view = RelicDialog.new()
    CCBLoadFile('RelicDialog', view)
    if view:initView(params) then
        return view
    end
end

function RelicDialog:initView(params)
    if not self:init(true, 1) then
    	return false
	end
    registerTouchHandler(self)
    --params {title,content}
    --52226956=提示
    local title = params.title or getLang('52226956')
    self.m_titleLabel:setString(title)
    local content = params.content
    self.m_lblContent:setString(content)
    self.m_btn1:setVisible(false)
    self.m_btn2:setVisible(false)
    return true
end

function RelicDialog:setButtonState(params)
    -- params[{title,callback},{}]
    self.m_btnParams = params
    local num = #params
    if num == 1 then
        self.m_btn1:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.m_btn1, params[1].title or getLang("110031"))
    elseif num == 2 then
        self.m_btn1:setVisible(true)
        self.m_btn1:setPositionX(-120)
        CCCommonUtilsForLua:setButtonTitle(self.m_btn1, params[1].title or getLang("110031")) --确定
        self.m_btn2:setVisible(true)
        self.m_btn2:setPositionX(120)
        CCCommonUtilsForLua:setButtonTitle(self.m_btn2, params[2].title or getLang("60000027")) --取消
    end
end

function RelicDialog:onTouchBegan(x, y)
    if not isTouchInside(self.m_touchNode,x,y) then
        return true
    end

    return false
end

function RelicDialog:onTouchMoved(x, y)
	
end

function RelicDialog:onTouchEnded(x, y)
    if not isTouchInside(self.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function RelicDialog:onClickButton1()
    local params = self.m_btnParams[1]
    local callback = params.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

function RelicDialog:onClickButton2()
    local params = self.m_btnParams[2]
    local callback = params.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

return RelicDialog
--@Description: 海报功能+王国新闻整合
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-06 15:15:27

local PosterMainView = class("PosterMainView",function() 
    return PopupBaseView:create()
end)

function PosterMainView:create(index, firstPopUp)
    local view = PosterMainView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PosterMainView.ccbi",5,nil,true,{"onClickPosterBtn","onClickBlogBtn","onTipBtnClick","onClickBack"})
    if view:initView(index, firstPopUp) then
        return view
    end
end

function PosterMainView:initView(index, firstPopUp)
    self.firstPopUp = firstPopUp and firstPopUp or false
    local oldSize = self.ui.m_listNode:getContentSize()
    local fun_on = CCCommonUtilsForLua:isFunOpenByKey("function_newsletter") --海报开关
    
    --海报功能打开，检查下是否有合法可展示的海报，如果没有依然不显示
    if fun_on then
        local data = require("game.blog.PosterViewController"):getInstance():checkAndGetData()
        if #data == 0 then
            fun_on = false
        end
    end
    local _addY = fun_on and 0 or 60
    self.viewSize = cc.size(oldSize.width, oldSize.height + _addY)
    self.ui.m_listNode:setContentSize(self.viewSize)
    self.ui.m_toggleNode:setVisible(fun_on)

    if not fun_on or (index and index == 2) then                
        self:onClickBlogBtn()
    else
        self:onClickPosterBtn()
    end
    self.ui.m_titleTxt:setString(getLang("168103"))
    -- 670863=今日头条
    -- 670864=即将上线
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_posterBtn, getLang("670864"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_blogBtn, getLang("670863"))
    return true
end

function PosterMainView:onClickPosterBtn( )
    self.ui.m_posterBtn:setEnabled(false)
    self.ui.m_blogBtn:setEnabled(true)
    local curView = self.ui.m_listNode:getChildByTag(2)
    if curView then
        curView:setVisible(false)
    end
    local posterView = self.ui.m_listNode:getChildByTag(1)
    if posterView == nil then
        posterView = Drequire("game.blog.PosterView"):create(self.viewSize)
        posterView:setTag(1)
        self.ui.m_listNode:addChild(posterView)
    else
        posterView:setVisible(true)
    end
end

function PosterMainView:onClickBlogBtn( )
    self.ui.m_posterBtn:setEnabled(true)
    self.ui.m_blogBtn:setEnabled(false)
    local curView = self.ui.m_listNode:getChildByTag(1)
    if curView then
        curView:setVisible(false)
    end
    local blogView = self.ui.m_listNode:getChildByTag(2)
    if blogView == nil then
        blogView = Drequire("game.blog.BlogView"):create(self.firstPopUp,self.viewSize)
        blogView:setTag(2)
        self.ui.m_listNode:addChild(blogView)
    else
        blogView:setVisible(true)
    end
end

function PosterMainView:onClickBack( )
    self:call("closeSelf")
end

function PosterMainView:onTipBtnClick()
    LuaController:call("showFAQ","45251")
end

return PosterMainView
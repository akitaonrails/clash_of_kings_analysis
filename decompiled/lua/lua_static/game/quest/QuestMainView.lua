--[[ 
    任务主界面
 ]]
 local QuestMainView = class("QuestMainView",function ()
    return PopupBaseView:create()
end)

function QuestMainView:create()
    local view = QuestMainView.new()
    Drequire("game.quest.QuestMainView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function QuestMainView:initView()
    local view = Drequire("game.quest.QuestMainLayer"):create(self:getContentSize())
    self:addChild(view)
    return true
end

function QuestMainView:onEnter()
    self:setTitleName(getLang("107500"))    --107500=任务
end

return QuestMainView
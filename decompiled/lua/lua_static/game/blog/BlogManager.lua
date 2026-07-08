BlogManager = BlogManager or {}
local Utils = Drequire('game.formationTrain.utils.Utils')

--------------------------- 发送请求 Start ---------------------------
local BLogInfoGetCmd = class("BLogInfoGetCmd", LuaCommandBase)
function BLogInfoGetCmd:create(firstPopup)
    local ret = BLogInfoGetCmd.new()
    ret:initWithName("blogs.view")
    ret.firstPopup = firstPopup
    return ret
end

function BLogInfoGetCmd:handleReceive(dict)

    MyPrint("BLogInfoGetCmd:handleReceive ")

    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "blogs.view" then
        return false
    end

    local paramTable = dictToLuaTable(dict)
    if nil ~= paramTable.errorCode and paramTable.errorCode ~= "" then
        dump("BLogInfoGetCmd.create errorCode...")
        LuaController:flyHint("", "", getLang(paramTable.errorCode))
        return true
    end
    
    -- dump(paramTable,"blogInfo getBack: ")
    BlogManager.refreshBlogInfo(paramTable.params.blogs)

    if self.firstPopup and paramTable.params.blogs and #paramTable.params.blogs > 0 then
        CCSafeNotificationCenter:call("postNotification", "blogView_firstPopup")
    end

    return true
end
--------------------------- 发送请求 End ---------------------------

function BlogManager.getBlogInfo(firstPopup)
    MyPrint("BlogManager.getBlogInfo")

    local cmd = BLogInfoGetCmd:create(firstPopup)
    -- ret:putParam("skillId", CCString:create(skillId))
    cmd:send()
end

function BlogManager.refreshBlogInfo(params)
    if params == nil then
        MyPrint("BlogManager manager params is nil")
        return 
    end
    BlogManager.BlogInfo = params
    for _, blog in ipairs(BlogManager.BlogInfo) do
        -- 更新公告 标题以##开头
        blog.isUpdate = string.match(blog.title, "^##") ~= nil
        if blog.isUpdate then
            blog.title = string.sub(blog.title, 3)
            blog.content = string.gsub(blog.content, "\\n", "\n")
        end

        if blog.createTime then
            blog.sortTime = Utils.formatDateToTime(blog.createTime)
        else
            blog.sortTime = blog.nowTime
        end
    end

    -- 按照创建时间排序
    table.sort(BlogManager.BlogInfo, function (a, b)
        return a.sortTime > b.sortTime
    end)

    BlogManager.createTime = 0
    if nil ~= BlogManager.BlogInfo[1] and nil ~= BlogManager.BlogInfo[1].nowTime then
        BlogManager.createTime = tonumber(BlogManager.BlogInfo[1].nowTime)
        -- MyPrint("BlogManager createTime: ",BlogManager.createTime)
    end

    CCSafeNotificationCenter:call("postNotification", "blogView_refresh")
    -- dump(BlogManager.BlogInfo,"BlogManager refreshBlogInfo: ")
end

return BlogManager





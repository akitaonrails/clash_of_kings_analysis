-- 双向链表类
local DoubleLinkedList = {}
DoubleLinkedList.__index = DoubleLinkedList

-- 1. 创建新链表（构造函数）
function DoubleLinkedList.new()
    local self = setmetatable({}, DoubleLinkedList)
    self.head = nil  -- 表头
    self.tail = nil  -- 表尾（优化尾插）
    self.size = 0    -- 链表长度
    return self
end

-- 2. 创建节点（内部辅助方法）
local function createNode(data)
    return {
        data = data,
        prev = nil,  -- 指向上一个节点
        next = nil   -- 指向下一个节点
    }
end

-- 3. 表头插入（O(1)），返回创建的节点，便于调用方持有以实现 O(1) 删除
function DoubleLinkedList:insertAtHead(data)
    local newNode = createNode(data)
    if not self.head then  -- 链表为空，表头=表尾=新节点
        self.head = newNode
        self.tail = newNode
    else
        newNode.next = self.head  -- 新节点 next 指向原表头
        self.head.prev = newNode  -- 原表头 prev 指向新节点
        self.head = newNode       -- 更新表头
    end
    self.size = self.size + 1
    return newNode
end

-- 4. 表尾插入（O(1)，双向链表核心优势），返回创建的节点
function DoubleLinkedList:insertAtTail(data)
    local newNode = createNode(data)
    if not self.tail then  -- 链表为空，表头=表尾=新节点
        self.head = newNode
        self.tail = newNode
    else
        newNode.prev = self.tail  -- 新节点 prev 指向原表尾
        self.tail.next = newNode  -- 原表尾 next 指向新节点
        self.tail = newNode       -- 更新表尾
    end
    self.size = self.size + 1
    return newNode
end

--- 在已知结点前插入（O(1)）。node 须为当前链表中结点；若 node 为头则等同 insertAtHead
function DoubleLinkedList:insertBefore(node, data)
    if not node then
        return nil
    end
    if node == self.head then
        return self:insertAtHead(data)
    end
    local prev = node.prev
    if not prev then
        return nil
    end
    local newNode = createNode(data)
    newNode.prev = prev
    newNode.next = node
    prev.next = newNode
    node.prev = newNode
    self.size = self.size + 1
    return newNode
end

--- 在已知结点后插入（O(1)）。若 node 为尾则等同 insertAtTail
function DoubleLinkedList:insertAfter(node, data)
    if not node then
        return nil
    end
    if node == self.tail then
        return self:insertAtTail(data)
    end
    local nextN = node.next
    if not nextN then
        return nil
    end
    local newNode = createNode(data)
    newNode.prev = node
    newNode.next = nextN
    node.next = newNode
    nextN.prev = newNode
    self.size = self.size + 1
    return newNode
end

--- 按下标插入，索引从 1 开始；新元素插入后会成为第 index 个。
--- 合法范围 index ∈ [1, size + 1]（size+1 表示尾部追加，与 insertAtTail 一致）
function DoubleLinkedList:insertAt(index, data)
    if type(index) ~= "number" or index < 1 or index > self.size + 1 then
        print(("DoubleLinkedList:insertAt 索引非法，有效 [1, %d]，当前 size=%d"):format(self.size + 1, self.size))
        return nil
    end
    if index == 1 then
        return self:insertAtHead(data)
    end
    if index == self.size + 1 then
        return self:insertAtTail(data)
    end
    local current = self.head
    for _ = 2, index do
        current = current.next
    end
    return self:insertBefore(current, data)
end

-- 5. 按索引查找节点（O(n)）
function DoubleLinkedList:findByIndex(index)
    if index < 1 or index > self.size then
        print("索引超出范围")
        return nil
    end
    -- 优化：根据索引位置选择从表头或表尾遍历（减少次数）
    local current
    if index <= self.size / 2 then  -- 前半段：从表头遍历
        current = self.head
        for i = 2, index do
            current = current.next
        end
    else  -- 后半段：从表尾遍历
        current = self.tail
        for i = self.size - 1, index, -1 do
            current = current.prev
        end
    end
    return current
end

-- 6. 按值查找节点（O(n)）
function DoubleLinkedList:findByValue(value)
    local current = self.head
    while current do
        if current.data == value then
            return current
        end
        current = current.next
    end
    --print("未找到值：" .. tostring(value))
    return nil
end

-- 7. 删除指定节点（O(1)，已知节点时）
--    防御：重复 remove、遍历中已摘除的节点 prev/next 为 nil 时不再执行 node.prev.next，避免崩溃
function DoubleLinkedList:removeNode(node)
    if not node or self.size <= 0 then
        return
    end

    local isHead = (node == self.head)
    local isTail = (node == self.tail)

    if not isHead and not isTail then
        if not node.prev or not node.next then
            return
        end
    end

    if self.head == self.tail then
        self.head = nil
        self.tail = nil
    elseif isHead then
        self.head = self.head.next
        if self.head then
            self.head.prev = nil
        else
            self.tail = nil
        end
    elseif isTail then
        self.tail = self.tail.prev
        if self.tail then
            self.tail.next = nil
        else
            self.head = nil
        end
    else
        node.prev.next = node.next
        node.next.prev = node.prev
    end

    self.size = self.size - 1
    node.prev = nil
    node.next = nil
end

-- 8. 按值删除节点（O(n)）
function DoubleLinkedList:removeByValue(value)
    local node = self:findByValue(value)
    if node then
        self:removeNode(node)
    end
end

-- 9. 正序遍历（表头→表尾，O(n)）
--    callback 返回 true 时提前终止（与 SingleLinkedList:traverse 对齐）
--    遍历过程中允许删除当前节点（预先缓存 next，不会出问题）
function DoubleLinkedList:traverse(callback)
    local current = self.head
    while current do
        local nextNode = current.next
        if callback(current.data) then
            break
        end
        current = nextNode
    end
end

function DoubleLinkedList:traverseForwardWithNode(callback)
    local current = self.head
    while current do
        local nextNode = current.next
        if callback(current, current.data) then
            break
        end
        current = nextNode
    end
end

function DoubleLinkedList:traverseForward(callback)
    self:traverse(callback)
end

-- 10. 逆序遍历（表尾→表头，O(n)）
function DoubleLinkedList:traverseBackward(callback)
    local current = self.tail
    while current do
        local prevNode = current.prev
        if callback(current.data) then
            break
        end
        current = prevNode
    end
end

-- 11. 清空链表（O(1)）
function DoubleLinkedList:clear()
    self.head = nil
    self.tail = nil
    self.size = 0
end

function DoubleLinkedList:getSize()
    return self.size
end

-- 12. 打印链表（辅助调试）
function DoubleLinkedList:printList()
    local result = "正序："
    self:traverseForward(function(data)
        result = result .. tostring(data) .. " ↔ "
    end)
    print(result .. "nil（长度：" .. self.size .. "）")
    
    -- 可选：打印逆序
    local reverseResult = "逆序："
    self:traverseBackward(function(data)
        reverseResult = reverseResult .. tostring(data) .. " ↔ "
    end)
    print(reverseResult .. "nil")
end

function DoubleLinkedList:getTail()
    if self.tail then
        return self.tail.data
    end
    return nil
end

function DoubleLinkedList:getHead()
    if self.head then
        return self.head.data
    end
    return nil
end

return DoubleLinkedList
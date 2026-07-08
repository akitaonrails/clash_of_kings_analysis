-- "SingleLinkedList"：历史接口保持兼容，内部已升级为双链表实现。
--
-- 升级目的：原版三大热点接口都是 O(N) —— insertAtTail 没存 tail、removeNode 要现场找 prev、
-- removeByValue 先 find 再 remove ——     在 Bullet/Soldier/HpBar/Block/Barrel 这些「每帧大量
-- insert/remove」的系统里整体退化成 O(N²)，是 paoku 卡顿的主要源头之一。
-- 升级后：
--   insertAtHead / insertAtTail / popFront / removeNode 全 O(1)；
--   removeByValue 仍 O(N)（find 阶段没办法），但 remove 本身 O(1)；
--   传统 .next 单向遍历语义不变（traverse 等不动），现有调用方零修改。
-- 想吃 O(1) 删除的新代码：先把 insertAtTail 的返回 node 缓存到对象上，下次 removeNode(node)。
local SingleLinkedList = {}
SingleLinkedList.__index = SingleLinkedList

function SingleLinkedList.new()
    local self = setmetatable({}, SingleLinkedList)
    self.head = nil
    self.tail = nil
    self.size = 0
    return self
end

local function createNode(data)
    return {
        data = data,
        next = nil,
        prev = nil,
    }
end

function SingleLinkedList:insertAtHead(data)
    local newNode = createNode(data)
    newNode.next = self.head
    if self.head then
        self.head.prev = newNode
    else
        -- 空链表：head 与 tail 都指向新节点
        self.tail = newNode
    end
    self.head = newNode
    self.size = self.size + 1
    return newNode
end

-- O(1)：维护 tail 指针，避免老版本每次 insert 都从 head 走到底
function SingleLinkedList:insertAtTail(data)
    local newNode = createNode(data)
    if not self.tail then
        self.head = newNode
        self.tail = newNode
    else
        newNode.prev = self.tail
        self.tail.next = newNode
        self.tail = newNode
    end
    self.size = self.size + 1
    return newNode
end

function SingleLinkedList:findByIndex(index)
    if index < 1 or index > self.size then
        print("索引超出范围")
        return nil
    end
    local current = self.head
    local count = 1
    while current and count < index do
        current = current.next
        count = count + 1
    end
    return current
end

function SingleLinkedList:findByValue(value)
    local current = self.head
    while current do
        if current.data == value then
            return current
        end
        current = current.next
    end
    return nil
end

-- O(1)：节点自带 prev，不需要再从 head 扫一遍找前驱
function SingleLinkedList:removeNode(node)
    if not node or not self.head then
        return
    end
    local prevNode = node.prev
    local nextNode = node.next
    if prevNode then
        prevNode.next = nextNode
    else
        self.head = nextNode
    end
    if nextNode then
        nextNode.prev = prevNode
    else
        self.tail = prevNode
    end
    node.prev = nil
    node.next = nil
    self.size = self.size - 1
end

-- find 阶段仍是 O(N)；想做到 O(1) 的调用方请缓存 insertAtTail 返回的 node，
-- 改用 removeNode(node)。
function SingleLinkedList:removeByValue(value)
    local node = self:findByValue(value)
    if node then
        self:removeNode(node)
    end
end

function SingleLinkedList:traverse(callback)
    local current = self.head
    while current do
        -- 提前抓 next：callback 内若把当前 node remove 掉（hp 系统的常用模式），
        -- current.next 仍能拿到正确下一项，不会因为 removeNode 把 next 置 nil 而提前终止
        local nextNode = current.next
        local isBreak = callback(current.data)
        if isBreak then
            break
        end
        current = nextNode
    end
end

function SingleLinkedList:clear()
    self.head = nil
    self.tail = nil
    self.size = 0
end

function SingleLinkedList:printList()
    local result = "链表："
    self:traverse(function(data)
        result = result .. tostring(data) .. " → "
    end)
    print(result .. "nil（长度：" .. self.size .. "）")
end

function SingleLinkedList:getSize()
    return self.size
end

-- O(1)
function SingleLinkedList:popFront()
    if not self.head then
        return nil
    end
    local node = self.head
    local data = node.data
    self.head = node.next
    if self.head then
        self.head.prev = nil
    else
        self.tail = nil
    end
    self.size = self.size - 1
    return data
end

return SingleLinkedList

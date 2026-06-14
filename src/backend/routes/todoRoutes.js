const express = require('express');
const { getTodos, addTodo, toggleComplete, removeTodo } = require('../controllers/todoController');
const authMiddleware = require('../middleware/authMiddleware');
const router = express.Router();

router.use(authMiddleware);

router.get('/', getTodos);
router.post('/', addTodo);
router.patch('/:id', toggleComplete);
router.delete('/:id', removeTodo);

module.exports = router;